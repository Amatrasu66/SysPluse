// Compared with the Windows SDK's own headers: every offset `core/win_layout.blood` and
// `core/win_collect.blood` rely on. Compiling this file is the test.
//   clang -std=c23 -fsyntax-only tools/windows/layout.c
#define WIN32_LEAN_AND_MEAN
#define UNICODE
#include <winsock2.h>
#include <ws2tcpip.h>
#include <windows.h>
#include <iphlpapi.h>
#include <netioapi.h>
#include <pdh.h>
#include <pdhmsg.h>
#include <powrprof.h>
#include <shellapi.h>
#include <winioctl.h>
#include <winternl.h>
#include <stddef.h>

#define AT(type, field, offset) _Static_assert(offsetof(type, field) == (offset), #type "." #field)
#define SIZE(type, size) _Static_assert(sizeof(type) == (size), #type)
#define IS(name, value) _Static_assert((unsigned long long)(name) == (unsigned long long)(value), #name)

SIZE(SYSTEM_PROCESSOR_PERFORMANCE_INFORMATION, 48);
AT(SYSTEM_PROCESSOR_PERFORMANCE_INFORMATION, IdleTime, 0);
AT(SYSTEM_PROCESSOR_PERFORMANCE_INFORMATION, KernelTime, 8);
AT(SYSTEM_PROCESSOR_PERFORMANCE_INFORMATION, UserTime, 16);

// The SDK names only some fields of these two. The private working set, the times, the thread
// states and the page file list are undocumented; `core/windows_tests.blood` checks what they yield.
SIZE(SYSTEM_PROCESS_INFORMATION, 256);
AT(SYSTEM_PROCESS_INFORMATION, NextEntryOffset, 0);
AT(SYSTEM_PROCESS_INFORMATION, NumberOfThreads, 4);
AT(SYSTEM_PROCESS_INFORMATION, ImageName, 56);
AT(SYSTEM_PROCESS_INFORMATION, UniqueProcessId, 80);
AT(SYSTEM_PROCESS_INFORMATION, WorkingSetSize, 144);
SIZE(SYSTEM_THREAD_INFORMATION, 80);
AT(SYSTEM_THREAD_INFORMATION, ThreadState, 68);
AT(SYSTEM_THREAD_INFORMATION, WaitReason, 72);

SIZE(MEMORYSTATUSEX, 64);
AT(MEMORYSTATUSEX, ullTotalPhys, 8);
AT(MEMORYSTATUSEX, ullAvailPhys, 16);
SIZE(OSVERSIONINFOW, 276);
AT(OSVERSIONINFOW, dwMajorVersion, 4);
AT(OSVERSIONINFOW, dwMinorVersion, 8);
AT(OSVERSIONINFOW, dwBuildNumber, 12);

SIZE(MIB_IFROW, 860);
AT(MIB_IFTABLE, table, 4);
AT(MIB_IFROW, dwIndex, 512);
SIZE(MIB_IF_ROW2, 1352);
AT(MIB_IF_ROW2, InterfaceIndex, 8);
AT(MIB_IF_ROW2, Alias, 28);
AT(MIB_IF_ROW2, Description, 542);
AT(MIB_IF_ROW2, Type, 1128);
AT(MIB_IF_ROW2, InterfaceAndOperStatusFlags, 1152);
AT(MIB_IF_ROW2, OperStatus, 1156);
AT(MIB_IF_ROW2, InOctets, 1208);
AT(MIB_IF_ROW2, OutOctets, 1280);
IS(IF_TYPE_SOFTWARE_LOOPBACK, 24);

SIZE(DISK_PERFORMANCE, 88);
AT(DISK_PERFORMANCE, BytesRead, 0);
AT(DISK_PERFORMANCE, BytesWritten, 8);
AT(DISK_PERFORMANCE, IdleTime, 32);
AT(DISK_PERFORMANCE, QueryTime, 56);
IS(IOCTL_DISK_PERFORMANCE, 0x70020);
SIZE(STORAGE_PROPERTY_QUERY, 12);
AT(STORAGE_DEVICE_DESCRIPTOR, ProductIdOffset, 16);
IS(IOCTL_STORAGE_QUERY_PROPERTY, 0x2D1400);

SIZE(SYSTEM_BATTERY_STATE, 32);
AT(SYSTEM_BATTERY_STATE, BatteryPresent, 1);
AT(SYSTEM_BATTERY_STATE, Charging, 2);
AT(SYSTEM_BATTERY_STATE, Discharging, 3);
AT(SYSTEM_BATTERY_STATE, MaxCapacity, 8);
AT(SYSTEM_BATTERY_STATE, RemainingCapacity, 12);
AT(SYSTEM_BATTERY_STATE, Rate, 16);
IS(SystemBatteryState, 5);

SIZE(PDH_FMT_COUNTERVALUE_ITEM_W, 24);
AT(PDH_FMT_COUNTERVALUE_ITEM_W, szName, 0);
AT(PDH_FMT_COUNTERVALUE_ITEM_W, FmtValue.CStatus, 8);
AT(PDH_FMT_COUNTERVALUE_ITEM_W, FmtValue.doubleValue, 16);
IS(PDH_FMT_DOUBLE | PDH_FMT_NOCAP100, 0x8200);
_Static_assert((int)PDH_MORE_DATA == -2147481646, "PDH_MORE_DATA");

SIZE(NOTIFYICONDATAW, 976);
AT(NOTIFYICONDATAW, hWnd, 8);
AT(NOTIFYICONDATAW, uID, 16);
AT(NOTIFYICONDATAW, uFlags, 20);
AT(NOTIFYICONDATAW, hIcon, 32);
AT(NOTIFYICONDATAW, szTip, 40);
AT(NOTIFYICONDATAW, szInfo, 304);
AT(NOTIFYICONDATAW, szInfoTitle, 820);
AT(NOTIFYICONDATAW, dwInfoFlags, 948);
IS(NIF_ICON | NIF_TIP | NIF_INFO, 0x16);

AT(TOKEN_USER, User.Sid, 0);
SIZE(TOKEN_USER, 16);
IS(PROCESS_QUERY_LIMITED_INFORMATION, 0x1000);
IS(PROCESS_TERMINATE, 1);
IS(TOKEN_QUERY, 8);
IS(RRF_RT_ANY, 0xFFFF);
IS(KEY_READ, 0x20019);
