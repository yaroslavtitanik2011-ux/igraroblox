#include <windows.h>
#include <tlhelp32.h>
#include <iostream>
#include <string>

DWORD GetProcId(const wchar_t* procName) {
    DWORD pid = 0;
    HANDLE snap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
    if (snap == INVALID_HANDLE_VALUE) return 0;
    PROCESSENTRY32W entry;
    entry.dwSize = sizeof(entry);
    if (Process32FirstW(snap, &entry)) {
        do {
            if (_wcsicmp(entry.szExeFile, procName) == 0) {
                pid = entry.th32ProcessID;
                break;
            }
        } while (Process32NextW(snap, &entry));
    }
    CloseHandle(snap);
    return pid;
}

int wmain(int argc, wchar_t* argv[]) {
    if (argc < 3) {
        std::wcout << L"Usage: injector.exe <process_name> <full_path_to_dll>\n";
        return 1;
    }
    const wchar_t* procName = argv[1];
    const wchar_t* dllPath = argv[2];

    DWORD pid = GetProcId(procName);
    if (!pid) { std::wcout << L"Process not found.\n"; return 1; }
    std::wcout << L"PID: " << pid << L"\n";

    HANDLE hProc = OpenProcess(PROCESS_ALL_ACCESS, FALSE, pid);
    if (!hProc) { std::wcout << L"OpenProcess failed: " << GetLastError() << L"\n"; return 1; }

    size_t pathSize = (wcslen(dllPath) + 1) * sizeof(wchar_t);
    LPVOID remoteMem = VirtualAllocEx(hProc, nullptr, pathSize,
                                      MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE);
    if (!remoteMem) { std::wcout << L"VirtualAllocEx failed.\n"; CloseHandle(hProc); return 1; }

    WriteProcessMemory(hProc, remoteMem, dllPath, pathSize, nullptr);

    HMODULE hKernel = GetModuleHandleW(L"kernel32.dll");
    LPTHREAD_START_ROUTINE loadLib =
        (LPTHREAD_START_ROUTINE)GetProcAddress(hKernel, "LoadLibraryW");

    HANDLE hThread = CreateRemoteThread(hProc, nullptr, 0, loadLib,
                                        remoteMem, 0, nullptr);
    if (!hThread) { std::wcout << L"CreateRemoteThread failed: " << GetLastError() << L"\n";
                    VirtualFreeEx(hProc, remoteMem, 0, MEM_RELEASE); CloseHandle(hProc); return 1; }

    WaitForSingleObject(hThread, INFINITE);
    std::wcout << L"Injection complete.\n";

    CloseHandle(hThread);
    VirtualFreeEx(hProc, remoteMem, 0, MEM_RELEASE);
    CloseHandle(hProc);
    return 0;
}
