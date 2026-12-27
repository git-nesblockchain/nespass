# NESPass — แผนพัฒนา

NESPass เป็น fork ของ KeePassXC (C++ / Qt, KDBX 3/4) ไม่ใช่ผู้เผยแพร่ KeePassXC ทางการ และไม่เปลี่ยน implementation ของระบบเข้ารหัส

## Windows 11 development

ใช้เครื่องทดสอบหรือ VM ที่ไม่ติดตั้ง KeePassXC และไม่มีฐานข้อมูลจริง เพราะ identity, IPC, registry และ package metadata ยังเป็นชื่อเดิม
ติดตั้ง Git, Visual Studio 2022 Build Tools, Windows SDK, CMake, vcpkg ตาม [คู่มือ upstream](https://github.com/keepassxreboot/keepassxc/wiki/Set-up-Build-Environment-on-Windows).
เปิด Developer PowerShell และทำงานจาก D: (ถ้ามี):

```powershell
Set-Location D:\
git clone --branch nespass-dev https://github.com/git-nesblockchain/nespass.git
Set-Location D:\nespass
.\nespass\Build-Preview.ps1
```

สคริปต์ใช้ toolchain vcpkg ที่ตั้งค่าแล้ว, ไม่ติดตั้งโปรแกรมลง Windows, ไม่เปลี่ยน firewall, ไม่เปิดพอร์ต, ไม่ซื้อบริการ และไม่ใช้รหัสผ่านจริง
การ build อาจต้องดาวน์โหลด dependencies จาก upstream และใช้ RAM/พื้นที่มาก แนะนำเครื่อง 16 GB มากกว่า host 4 GB

## Release gates
- R0: upstream fork + development branding (window title and CLI description).
- R1: ทำ application ID, IPC, config migration, browser native messaging, DBus, registry, file association, icon, signing metadata และ update URL เป็น NESPass แยกจาก upstream; ห้ามย้าย config ของ KeePassXC เดิมโดยอัตโนมัติ
- R2: สร้าง KDBX จำลอง; ทดสอบเปิด/บันทึก/ล็อกผิดรหัส/ไฟล์เสีย/การสำรองและกู้คืน; ตรวจ regression ของบน Windows และ Linux
- R3: Windows Hello แบบ interactive ตาม OS, TPM readiness, DPAPI CurrentUser แบบ mock; ไม่ข้าม MFA ไม่เปิด Master Password ให้ service
- R4: NES AutoLogin SDK แยก process; health/status เท่านั้น ไม่มี API dump secret; rotation แบบ mock หรือ official provider API ที่ได้รับอนุญาตภายหลัง
- R5: PearPass adapter ปิดไว้จนกว่าจะทดสอบ headless interface ที่รองรับจริง; ไม่ใช้ package ปลอม
- R6: build release จาก commit ที่ผ่าน review, signed MSI, checksum SHA256, source corresponding to binary, license and attributions, release notes
- R7: ส่ง manifest `NESBLOCKCHAIN.NESPass` ไปยัง WinGet ตาม schema ปัจจุบันหลังมี HTTPS installer ที่ตรวจสอบได้; ห้ามเผยแพร่ installer ที่ยังมี product/upgrade code ซ้ำ upstream หรือใช้ชื่อแพ็กเกจ upstream

คำสั่งเป้าหมาย (ยังใช้ไม่ได้):
```powershell
winget install --id NESBLOCKCHAIN.NESPass -e
```

## ข้อจำกัด
การเปลี่ยนชื่อ UI เป็น preview เท่านั้น ไม่ใช่การ rebrand installer เต็มรูปแบบ ยังไม่ได้ compile หรือทดสอบบนเครื่อง Windows จริง ไม่เปิดใช้กับข้อมูลจริงจนกว่าจะผ่าน gates ข้างต้น
