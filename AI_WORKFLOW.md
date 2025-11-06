# AI Development Workflow

## Quick Commands

### บันทึกงาน (ทุกครั้งที่ AI ทำงานเสร็จ)
```bash
./git-quick.sh save
```

### ย้อนกลับเมื่อมีปัญหา
```bash
./git-quick.sh rollback    # ย้อนกลับ 1 ครั้ง
./git-quick.sh rollback2   # ย้อนกลับ 2 ครั้ง
./git-quick.sh rollback3   # ย้อนกลับ 3 ครั้ง
```

### ตรวจสอบสถานะ
```bash
./git-quick.sh status      # ดูสถานะปัจจุบัน
./git-quick.sh history     # ดูประวัติ commits
```

### สำรองข้อมูล
```bash
./git-quick.sh backup      # สร้าง backup branch
```

## Strategy สำหรับ AI Development

1. **Auto-save**: AI จะบันทึกงานทุกครั้งที่ทำการเปลี่ยนแปลงสำคัญ
2. **Quick rollback**: สามารถย้อนกลับได้ในคำสั่งเดียว
3. **Branch strategy**: ใช้ dev branch สำหรับการพัฒนา, main สำหรับเวอร์ชันเสถียร
4. **Backup system**: สร้าง backup branch ก่อนการเปลี่ยนแปลงใหญ่

## ประโยชน์

- ✅ รวดเร็ว: ไม่ต้องพิมพ์คำสั่ง Git ยาวๆ
- ✅ ปลอดภัย: มี backup system
- ✅ ง่าย: คำสั่งเดียวทำได้หลายอย่าง
- ✅ ย้อนกลับได้: แก้ไขข้อผิดพลาดได้ทันที