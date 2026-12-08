# Spec & Formulas — Sign Skill (`MT-SIGN-LB-01_Motta_LightBox`)

## 1. Parent Dynamic Attributes (`g01_`–`g05_`)

| Key | Form Label | Access | Units | Default | หมายเหตุ |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `g01_01_sku` | `1.1 รหัสป้าย (SKU)` | `VIEW` | `STRING` | `MT-SIGN-LB-01-W60` | สูตร `CONCATENATE("MT-SIGN-LB-01-W", ROUND(g02_01_width, 0))` |
| `g01_02_name` | `1.2 ชื่อป้าย` | `VIEW` | `STRING` | `ป้ายกล่องไฟอะคริลิค Motta 60x5x12.5 cm` | อัปเดตตาม `W × D × H` |
| `g02_01_width` | `2.1 ความกว้างป้าย W (cm)` | `TEXTBOX` | `FLOAT` | `60.0` | ขั้นต่ำ `10.0 cm` |
| `g02_02_depth` | `2.2 ความลึกกล่องไฟ D (cm)` | `TEXTBOX` | `FLOAT` | `5.0` | ขั้นต่ำ `1.5 cm` |
| `g02_03_height` | `2.3 ความสูงป้าย H (cm)` | `TEXTBOX` | `FLOAT` | `12.5` | ขั้นต่ำ `4.0 cm` |
| `g02_04_acr_t` | `2.4 ความหนาแผ่นอะคริลิคกล่องไฟ (cm)` | `TEXTBOX` | `FLOAT` | `0.3` | ช่วง `0.15–1.5 cm` (คุมความหนาแผ่นอะคริลิคจริงทั้ง 6 ด้าน) |
| `g02_05_closed_bot` | `2.5 แผ่นปิดใต้กล่องไฟ` | `LIST` | `FLOAT` | `1` | `1=ปิดทึบ 6 ด้าน`, `0=เปิดใต้กล่องร้อยสายไฟ` |
| `g03_01_logo_mode` | `3.1 ตำแหน่งโลโก้ Motta` | `LIST` | `FLOAT` | `1` | `0=ไม่มี`, `1=ด้านหน้า (+Y)`, `2=ทั้ง 2 ด้าน (หน้า-หลัง)` |
| `g03_02_logo_t` | `3.2 ความหนานูนโลโก้ Motta (cm)` | `TEXTBOX` | `FLOAT` | `0.3` | ช่วง `0.1–3.0 cm` |
| `g03_03_logo_pct` | `3.3 สัดส่วนขนาดโลโก้เทียบกล่องไฟ (%)` | `TEXTBOX` | `FLOAT` | `68.0` | ช่วง `15–95%` คงอัตราส่วน `40.887 : 8.156` อัตโนมัติ |
| `g03_04_logo_ox` | `3.4 เลื่อนตำแหน่งโลโก้ซ้าย-ขวา (cm)` | `TEXTBOX` | `FLOAT` | `0.0` | ค่าบวกเลื่อน `+X`, ค่าลบเลื่อน `-X` |
| `g03_05_logo_oz` | `3.5 เลื่อนตำแหน่งโลโก้ขึ้น-ลง (cm)` | `TEXTBOX` | `FLOAT` | `0.0` | ค่าบวกเลื่อน `+Z`, ค่าลบเลื่อน `-Z` |
| `g04_01_bkt_on` | `4.1 เหล็กฉาก 2 รูเจาะยึดหลังป้าย (ซ้าย-ขวา)` | `LIST` | `FLOAT` | `1` | `0=ไม่มี`, `1=มี 2 ฝั่ง ซ้าย-ขวา` |
| `g04_02_bkt_w` | `4.2 ความกว้างเหล็กฉาก (cm)` | `TEXTBOX` | `FLOAT` | `4.0` | ขั้นต่ำ `2.0 cm`, สูงสุด `W/3` |
| `g04_03_bkt_ly` | `4.3 ความยาวขานอนยึดคาน (cm)` | `TEXTBOX` | `FLOAT` | `2.5` | ช่วง `1.5–15.0 cm` |
| `g04_04_bkt_lz` | `4.4 ความสูงขาตั้งยึดหลังป้าย (cm)` | `TEXTBOX` | `FLOAT` | `3.0` | ช่วง `1.5 cm .. H` |
| `g04_05_bkt_t` | `4.5 ความหนาเหล็กฉาก (cm)` | `TEXTBOX` | `FLOAT` | `0.3` | ช่วง `0.15–1.0 cm` |
| `g04_06_bkt_inset` | `4.6 ระยะร่นเหล็กฉากจากขอบซ้าย-ขวา (cm)` | `TEXTBOX` | `FLOAT` | `5.0` | ขั้นต่ำ `0.0 cm` |
| `g05_01_mat_box` | `5.1 รหัสสีแผ่นอะคริลิคกล่องไฟ` | `TEXTBOX` | `STRING` | `MT_Lightbox_Wine` | `RGB 113,52,72`, `alpha 0.85` |
| `g05_02_mat_logo` | `5.2 รหัสสีโลโก้ Motta (LED)` | `TEXTBOX` | `STRING` | `MT_Logo_White` | `RGB 255,255,255` |
| `g05_03_mat_bkt` | `5.3 รหัสสีเหล็กฉากยึดป้าย` | `TEXTBOX` | `STRING` | `MT_Outlet_Box` | `RGB 110,118,128` |
| `g05_04_summary` | `5.4 สรุปสเปกป้าย Light Box` | `VIEW` | `STRING` | `60x5x12.5 cm ...` | สรุปขนาด ความหนา โลโก้ และเหล็กฉาก 1 บรรทัด |

## 2. Part Catalog
- `Box_Front`, `Box_Back`, `Box_Top`, `Box_Bot`, `Box_Side_L`, `Box_Side_R` (`S01`–`S05`): แผ่นอะคริลิคกลวง 6 ด้านไม่ซ้อนทับกัน
- `Logo_Motta_Front`, `Logo_Motta_Back` (`S06-LOGO-F/B`): โลโก้ Motta อะคริลิคนูน 3D จาก `assets/motta_logo_loops.json`
- `Sign_Bkt_L`, `Sign_Bkt_R` (`H06-SIGN-BKT-L/R`): เหล็กฉาก Parametric 2 รูเจาะ (`Flange_Horiz`, `Flange_Vert`, `Screw_H1..2`, `Screw_V1..2`)
