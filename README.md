# chanakan-skills

รวม plugin และ skill สำหรับ [Claude Code](https://claude.com/claude-code) ที่ผมใช้อยู่: **313 plugin** (16 หมวด) และ **174 skill** (15 แหล่ง)

Repo นี้เป็น**สารบัญ** ไม่ได้ copy งานของใครมา ทุกตัวลงตรงจาก repo ของเจ้าของ

*A curated index of Claude Code plugins and skills. Nothing is copied here: everything installs from its original author's repository.*

## ต้องมีก่อน

- Claude Code และ Git
- Node.js (เฉพาะตอนลง skill เพราะใช้ `npx`)

## วิธีลง

### เลือกทีละตัวใน Claude Code (ทุก OS)

```
/plugin marketplace add notchanakan/chanakan-skills
/plugin
```

แล้วเลือกจากแท็บ Discover หรือลงตรงๆ เช่น `/plugin install pordee@chanakan-skills`

### ลงเป็นหมวด: Linux / macOS

```bash
git clone https://github.com/notchanakan/chanakan-skills.git
cd chanakan-skills
./install.sh --list
./install.sh --plugins design,writing --skills anthropics/skills
```

### ลงเป็นหมวด: Windows (PowerShell)

```powershell
git clone https://github.com/notchanakan/chanakan-skills.git
cd chanakan-skills
powershell -ExecutionPolicy Bypass -File .\install.ps1 -List
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Plugins design,writing -Skills anthropics/skills
```

| Linux / macOS | Windows | ผล |
|---|---|---|
| `--list` | `-List` | ดูหมวดและแหล่งทั้งหมด |
| `--plugins A,B` | `-Plugins A,B` | ลง plugin ตามหมวด หรือ `all` |
| `--skills X,Y` | `-Skills X,Y` | ลง skill ตามแหล่ง หรือ `all` |
| `--dry-run` | `-DryRun` | แสดงคำสั่ง ไม่ลงจริง |

ไม่เอาตัวไหน ลบบรรทัดนั้นใน `plugins.txt` หรือ `skills.txt` ก่อนรัน

## อ่านก่อนลง

- **ไม่แนะนำให้ลง `all`** ทุก plugin และ skill กิน context ทุก session เลือกเฉพาะหมวดที่ใช้
- Plugin และ skill รันด้วยสิทธิ์ของคุณ และเป็นงานของบุคคลที่สาม ดู repo ต้นทางก่อนลง
- หลายตัวต้อง login หรือมี API key ของบริการนั้นเอง
- Plugin หมวด `lsp` ต้องลง language server ในเครื่องแยก
- 14 plugin ล็อกไว้ที่ commit เก่า (มี `sha` ใน `marketplace.json`) เพราะต้นทางย้ายหรือลบไปแล้ว ตัวเหล่านี้ไม่ได้ update

## Credit และ license

ลิขสิทธิ์เป็นของเจ้าของแต่ละตัว และใช้ license ตาม repo ต้นทาง ลิงก์อยู่ที่ `homepage` ใน [`marketplace.json`](.claude-plugin/marketplace.json) และชื่อแหล่งใน [`skills.txt`](skills.txt)

เป็นเจ้าของงานแล้วอยากให้เอาออก เปิด issue ได้เลย
