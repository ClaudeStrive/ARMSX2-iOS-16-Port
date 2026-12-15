// SessionDiagnostics.mm — the marker lines the session log carries besides the engine's own output.

#include <atomic>
#include <csignal>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <exception>
#include <string>
#include <unistd.h>

#import <Foundation/Foundation.h>
#include <mach/mach.h>
#include <dlfcn.h>
#include <pthread.h>
#include <time.h>

#if defined(__APPLE__)
#include <TargetConditionals.h>
#if TARGET_OS_IPHONE
#include <os/proc.h>
#endif
#endif

#include "pcsx2/PerformanceMetrics.h"
#include "pcsx2/VMManager.h"

#include "IOSRuntime.h"

namespace
{
    std::atomic<bool> s_background{false};

    uint64_t s_startNs = 0;
    uint64_t s_prevNs = 0;
    uint64_t s_prevFrames = 0;
    dispatch_source_t s_timer = nil;
    dispatch_source_t s_memory = nil;

    double ElapsedSeconds()
    {
        return static_cast<double>(clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - s_startNs) / 1e9;
    }

    unsigned FootprintMiB()
    {
        task_vm_info_data_t info = {};
        mach_msg_type_number_t count = TASK_VM_INFO_COUNT;
        if (task_info(mach_task_self(), TASK_VM_INFO, reinterpret_cast<task_info_t>(&info), &count) != KERN_SUCCESS)
            return 0;
        return static_cast<unsigned>(info.phys_footprint >> 20);
    }

    long long HeadroomMiB()
    {
#if defined(__APPLE__) && TARGET_OS_IPHONE
        return static_cast<long long>(os_proc_available_memory() >> 20);
#else
        return 0;
#endif
    }

    const char* ThermalName()
    {
        switch ([NSProcessInfo processInfo].thermalState) {
            case NSProcessInfoThermalStateFair: return "fair";
            case NSProcessInfoThermalStateSerious: return "serious";
            case NSProcessInfoThermalStateCritical: return "critical";
            default: return "nominal";
        }
    }


    // Main-thread hang watchdog (iOS 16 port bring-up). The diagnostics queue
    // pings the main queue every tick; if the main thread has not answered for
    // 3 s it logs the main thread's CPU use and a frame-pointer backtrace, so a
    // frozen UI can be told apart as a busy loop or a blocked wait.
    std::atomic<uint64_t> s_mainBeatNs{0};
    uint64_t s_lastHangReportNs = 0;
    mach_port_t s_mainThreadPort = MACH_PORT_NULL;

    bool ReadWord(uintptr_t address, uintptr_t* out)
    {
        vm_size_t got = 0;
        return vm_read_overwrite(mach_task_self(), address, sizeof(uintptr_t),
                   reinterpret_cast<vm_address_t>(out), &got) == KERN_SUCCESS && got == sizeof(uintptr_t);
    }

    void LogFrame(int index, uintptr_t pc)
    {
        Dl_info info = {};
        if (pc && dladdr(reinterpret_cast<void*>(pc), &info) && info.dli_fname)
        {
            const char* image = strrchr(info.dli_fname, '/');
            image = image ? image + 1 : info.dli_fname;
            fprintf(stderr, "@@MAIN_HANG_FRAME@@ %d %s+0x%lx %s+0x%lx\n", index, image,
                static_cast<unsigned long>(pc - reinterpret_cast<uintptr_t>(info.dli_fbase)),
                info.dli_sname ? info.dli_sname : "?",
                static_cast<unsigned long>(info.dli_saddr ? pc - reinterpret_cast<uintptr_t>(info.dli_saddr) : 0));
        }
        else
        {
            fprintf(stderr, "@@MAIN_HANG_FRAME@@ %d 0x%lx\n", index, static_cast<unsigned long>(pc));
        }
    }

    void ReportMainHang(double blockedSeconds)
    {
        if (s_mainThreadPort == MACH_PORT_NULL)
            return;
        thread_basic_info_data_t basic = {};
        mach_msg_type_number_t basicCount = THREAD_BASIC_INFO_COUNT;
        thread_info(s_mainThreadPort, THREAD_BASIC_INFO, reinterpret_cast<thread_info_t>(&basic), &basicCount);
        fprintf(stderr, "@@MAIN_HANG@@ t=%.1f blocked_s=%.1f cpu_pct=%.1f run_state=%d\n", ElapsedSeconds(),
            blockedSeconds, basic.cpu_usage * 100.0 / TH_USAGE_SCALE, basic.run_state);
#if defined(__arm64__)
        if (thread_suspend(s_mainThreadPort) != KERN_SUCCESS)
            return;
        arm_thread_state64_t state = {};
        mach_msg_type_number_t count = ARM_THREAD_STATE64_COUNT;
        if (thread_get_state(s_mainThreadPort, ARM_THREAD_STATE64, reinterpret_cast<thread_state_t>(&state), &count) == KERN_SUCCESS)
        {
            uintptr_t frames[48] = {};
            int n = 0;
            frames[n++] = static_cast<uintptr_t>(arm_thread_state64_get_pc(state));
            frames[n++] = static_cast<uintptr_t>(arm_thread_state64_get_lr(state));
            uintptr_t fp = static_cast<uintptr_t>(arm_thread_state64_get_fp(state));
            while (fp && n < 48)
            {
                uintptr_t next = 0, ret = 0;
                if (!ReadWord(fp, &next) || !ReadWord(fp + sizeof(uintptr_t), &ret))
                    break;
                frames[n++] = ret & 0x0000000FFFFFFFFFull; // strip any pointer-auth bits
                if (next <= fp)
                    break;
                fp = next;
            }
            thread_resume(s_mainThreadPort);
            for (int i = 0; i < n; i++)
                LogFrame(i, frames[i]);
        }
        else
        {
            thread_resume(s_mainThreadPort);
        }
#endif
        fflush(stderr);
    }

    void CheckMainResponsive(uint64_t ns)
    {
        dispatch_async(dispatch_get_main_queue(), ^{
            s_mainBeatNs.store(clock_gettime_nsec_np(CLOCK_UPTIME_RAW), std::memory_order_relaxed);
        });
        const uint64_t beat = s_mainBeatNs.load(std::memory_order_relaxed);
        if (beat == 0 || s_background.load())
            return;
        const double blocked = static_cast<double>(ns - beat) / 1e9;
        if (blocked < 3.0 || (s_lastHangReportNs && ns - s_lastHangReportNs < 10ull * NSEC_PER_SEC))
            return;
        s_lastHangReportNs = ns;
        ReportMainHang(blocked);
    }

    void Tick()
    {
        const uint64_t ns = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
        CheckMainResponsive(ns);
        const uint64_t frames = PerformanceMetrics::GetFrameNumber();
        // The counter restarts at 0 on every new game.
        const uint64_t delta = frames >= s_prevFrames ? frames - s_prevFrames : frames;
        const double dt = static_cast<double>(ns - s_prevNs) / 1e9;
        fprintf(stderr, "@@DIAG_PERF@@ t=%.1f fps=%.1f state=%d bg=%d headroom_mib=%lld mem_mib=%u thermal=%s\n",
            static_cast<double>(ns - s_startNs) / 1e9, dt > 0 ? static_cast<double>(delta) / dt : 0.0,
            static_cast<int>(VMManager::GetState()), s_background.load() ? 1 : 0,
            HeadroomMiB(), FootprintMiB(), ThermalName());
        s_prevFrames = frames;
        s_prevNs = ns;
    }

    void ObserveAppPhase(NSNotificationName name, bool background)
    {
        [[NSNotificationCenter defaultCenter] addObserverForName:name object:nil
            queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification*) {
                s_background = background;
                fprintf(stderr, "@@DIAG_APP@@ t=%.1f phase=%s\n", ElapsedSeconds(), background ? "background" : "foreground");
            }];
    }

    std::atomic<bool> s_fatalWritten{false};
    NSUncaughtExceptionHandler* s_prevException = nullptr;
    std::terminate_handler s_prevTerminate = nullptr;
    struct sigaction s_prevAbort = {};

    void WriteFatalMarker(const char* line, size_t length)
    {
        if (!s_fatalWritten.exchange(true))
            (void)!write(STDERR_FILENO, line, length);
    }

    void OnException(NSException* exception)
    {
        static const char line[] = "@@DIAG_FATAL@@ kind=exception\n";
        WriteFatalMarker(line, sizeof(line) - 1);
        if (s_prevException)
            s_prevException(exception);
    }

    void OnTerminate()
    {
        static const char line[] = "@@DIAG_FATAL@@ kind=terminate\n";
        WriteFatalMarker(line, sizeof(line) - 1);
        if (s_prevTerminate)
            s_prevTerminate();
        abort();
    }

    void OnAbort(int)
    {
        static const char line[] = "@@DIAG_FATAL@@ kind=sigabrt\n";
        WriteFatalMarker(line, sizeof(line) - 1);
        sigaction(SIGABRT, &s_prevAbort, nullptr);
        raise(SIGABRT);
    }

    void InstallFatalHooks()
    {
        s_prevException = NSGetUncaughtExceptionHandler();
        NSSetUncaughtExceptionHandler(&OnException);
        s_prevTerminate = std::set_terminate(&OnTerminate);
        struct sigaction action = {};
        action.sa_handler = &OnAbort;
        sigemptyset(&action.sa_mask);
        sigaction(SIGABRT, &action, &s_prevAbort);
    }

}

void ARMSX2SessionDiagnosticsStart()
{
    if (s_timer)
        return;
    s_startNs = s_prevNs = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    // pthread_main_thread_np is macOS-only, so take the port on the main thread itself.
    if ([NSThread isMainThread])
        s_mainThreadPort = mach_thread_self();
    else
        dispatch_async(dispatch_get_main_queue(), ^{ s_mainThreadPort = mach_thread_self(); });
    s_mainBeatNs.store(s_startNs);
    dispatch_queue_attr_t attr = dispatch_queue_attr_make_with_qos_class(DISPATCH_QUEUE_SERIAL, QOS_CLASS_UTILITY, 0);
    dispatch_queue_t queue = dispatch_queue_create("com.armsx2.session-diagnostics", attr);
    s_timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    dispatch_source_set_timer(s_timer, dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), NSEC_PER_SEC,
        100 * NSEC_PER_MSEC);
    dispatch_source_set_event_handler(s_timer, ^{ Tick(); });
    dispatch_resume(s_timer);

    s_memory = dispatch_source_create(DISPATCH_SOURCE_TYPE_MEMORYPRESSURE, 0,
        DISPATCH_MEMORYPRESSURE_WARN | DISPATCH_MEMORYPRESSURE_CRITICAL, queue);
    dispatch_source_set_event_handler(s_memory, ^{
        const bool critical = dispatch_source_get_data(s_memory) & DISPATCH_MEMORYPRESSURE_CRITICAL;
        fprintf(stderr, "@@DIAG_MEM@@ t=%.1f level=%s\n", ElapsedSeconds(), critical ? "critical" : "warn");
    });
    dispatch_resume(s_memory);

    ObserveAppPhase(UIApplicationDidEnterBackgroundNotification, true);
    ObserveAppPhase(UIApplicationWillEnterForegroundNotification, false);
    InstallFatalHooks();
}

namespace
{
    // One line per write, so the quoted title is cut on a character boundary.
    std::string CleanTitle(const std::string& title)
    {
        std::string out;
        for (const char c : title)
            out += c == '"' ? '\'' : (static_cast<unsigned char>(c) < 0x20 || c == 0x7f) ? ' ' : c;
        if (out.size() > 120) {
            size_t n = 120;
            while (n > 0 && (static_cast<unsigned char>(out[n]) & 0xC0) == 0x80)
                --n;
            out.resize(n);
        }
        return out;
    }

    std::string CleanSerial(const std::string& serial)
    {
        std::string out;
        for (const char c : serial)
            out += (isalnum(static_cast<unsigned char>(c)) && static_cast<unsigned char>(c) < 0x80) || c == '.' || c == '_' || c == '-' ? c : '_';
        return out.empty() ? "-" : out;
    }

    std::string DiscFormat(const std::string& elf_override, const std::string& disc_path)
    {
        if (disc_path.empty())
            return elf_override.empty() ? "none" : "elf";
        const size_t dot = disc_path.rfind('.');
        if (dot == std::string::npos || disc_path.find('/', dot) != std::string::npos)
            return "none";
        std::string ext = disc_path.substr(dot + 1);
        for (char& c : ext)
            c = static_cast<char>(tolower(static_cast<unsigned char>(c)));
        if (ext.empty())
            return "none";
        // Printed unquoted into a marker, so the value must come from a closed set.
        for (const char* known : {"iso", "bin", "chd", "cso", "zso", "gz", "img", "mdf", "nrg", "elf", "cue"})
        {
            if (ext == known)
                return ext;
        }
        return "other";
    }
}

void ARMSX2SessionDiagnosticsGame(const std::string& title, const std::string& elf_override, const std::string& disc_path,
    const std::string& serial, unsigned int disc_crc, unsigned int current_crc)
{
    // The host reports an empty game on shutdown.
    if (title.empty() && serial.empty() && elf_override.empty() && !disc_crc && !current_crc)
        return;
    fprintf(stderr, "@@DIAG_GAME@@ t=%.1f serial=%s crc=%08X cur_crc=%08X fmt=%s title=\"%s\"\n", ElapsedSeconds(),
        CleanSerial(serial).c_str(), disc_crc, current_crc, DiscFormat(elf_override, disc_path).c_str(),
        CleanTitle(title).c_str());
}

void ARMSX2SessionDiagnosticsStop()
{
    fprintf(stderr, "@@DIAG_STOP@@ t=%.1f\n", ElapsedSeconds());
}
