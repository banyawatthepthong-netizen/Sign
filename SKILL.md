---
name: sign
description: >-
  Sign — Living standard and generator skill for Motta Acrylic Light Box Signs and
  Signage Dynamic Components in SketchUp (via live SketchUp MCP Ruby evaluation).
  Use whenever the user mentions "Sign", "Light Box", "ป้ายกล่องไฟ", "ป้ายโลโก้",
  or wants to build, inspect, modify, or standardize SketchUp Dynamic Component
  signage, acrylic light boxes, 3D logos, or sign mounting brackets.
---

# Sign — Motta Signage & Acrylic Light Box Standard (V1.0.0)

สกิลมาตรฐานการสร้าง **ป้ายกล่องไฟอะคริลิคและป้ายโลโก้ Dynamic Component** ใน SketchUp ของแบรนด์ **Motta** (รองรับการพัฒนาแบบ Living Skill เชื่อม GitHub `https://github.com/banyawatthepthong-netizen/Sign.git` และทำงานร่วมกับสกิลเฟอร์นิเจอร์ `banstd-skill-v1`)

## Living Skill Workflow (กฎการอัปเดตสกิลทุกครั้ง)
1. `git pull --rebase origin main` ใน `C:\Users\Palm\.gemini\config\skills\Sign` ก่อนเริ่มแก้
2. แก้ไขสคริปต์หลัก [`scripts/create_motta_lightbox_sign.rb`](./scripts/create_motta_lightbox_sign.rb) (และซิงก์ไฟล์ตัวอย่างใน workspace หากมี)
3. ทดสอบรันจริงบน SketchUp MCP ผ่าน [`scripts/run_sketchup_mcp.py`](./scripts/run_sketchup_mcp.py) ยืนยัน **`0 DC errors`** และ **`0 3D clashes`**
4. อัปเดต `SKILL.md`, [`references/spec_and_formulas.md`](./references/spec_and_formulas.md), และ [`CHANGELOG.md`](./CHANGELOG.md)
5. `git add -A && git commit && git push origin main` ขึ้น GitHub (`banyawatthepthong-netizen/Sign`)

---

## แม่แบบหลัก: `MT-SIGN-LB-01_Motta_LightBox` (ป้ายกล่องไฟอะคริลิค Motta)

| หมวด (Work-Scope Group) | Prefix | พารามิเตอร์หลักและค่าตั้งต้น |
|---|---|---|
| **1. ข้อมูลป้าย (Sign SKU)** | `g01_` | `g01_01_sku` (`MT-SIGN-LB-01-W60`), `g01_02_name` (อัปเดตตามขนาดจริงอัตโนมัติ) |
| **2. ขนาดและความหนาแผ่นอะคริลิคกล่องไฟ** | `g02_` | `g02_01_width` (`60.0 cm`), `g02_02_depth` (`5.0 cm`), `g02_03_height` (`12.5 cm`), `g02_04_acr_t` (`0.3 cm` = 3 มม., ปรับ `0.15–1.5 cm`), `g02_05_closed_bot` (`1` ปิดทึบ 6 ด้าน / `0` เปิดใต้กล่องร้อยสายไฟ) |
| **3. โลโก้ Motta อะคริลิค 3D** | `g03_` | `g03_01_logo_mode` (`0` ไม่มี / `1` ด้านหน้า `+Y` / `2` ทั้ง 2 ด้าน), `g03_02_logo_t` (`0.3 cm` ความหนานูน, ปรับ `0.1–3.0 cm`), `g03_03_logo_pct` (`68.0%` สัดส่วนเทียบกล่องไฟ), `g03_04_logo_ox` (`0.0 cm`), `g03_05_logo_oz` (`0.0 cm`) |
| **4. เหล็กฉากยึดหลังป้าย (2 รูเจาะ)** | `g04_` | `g04_01_bkt_on` (`1` มี 2 ฝั่งซ้าย-ขวา), `g04_02_bkt_w` (`4.0 cm`), `g04_03_bkt_ly` (`2.5 cm`), `g04_04_bkt_lz` (`3.0 cm`), `g04_05_bkt_t` (`0.3 cm` = 3 มม.), `g04_06_bkt_inset` (`5.0 cm`) |
| **5. วัสดุและสรุปสเปก** | `g05_` | `g05_01_mat_box` (`MT_Lightbox_Wine`), `g05_02_mat_logo` (`MT_Logo_White`), `g05_03_mat_bkt` (`MT_Outlet_Box`), `g05_04_summary` |

## จุดเด่นโครงสร้างและกฎ SketchUp DC
- **กล่องไฟอะคริลิคกลวง 6 แผ่นแยกชิ้นจริง (`Box_Front/Back/Top/Bot/Side_L/Side_R`)**: ไร้รอยทับซ้อน (`0 clashes`) สามารถเปลี่ยนความหนาแผ่นอะคริลิคได้อิสระ และเปิดแผ่นล่างเพื่อเดินสายไฟ LED เข้าภายในกล่องได้
- **โลโก้ Motta 3D เวกเตอร์แท้ (`assets/motta_logo_loops.json`)**: สร้างจากเส้นขอบและรูเจาะจริง (`6` รูปทรง `M-o-t-t-a` + ใบไม้) รักษาอัตราส่วน `40.887 : 8.156` เสมอ และปรับความหนานูน/สัดส่วน/ตำแหน่งได้อิสระ
- **เหล็กฉาก 2 รูเจาะแบบ Parametric (`Sign_Bkt_L/R`)**: แยกชิ้น `Flange_Horiz`, `Flange_Vert` และหัวสกรู 4 ตัวขนาดคงที่ `Ø0.5 cm` จึงปรับกว้าง/ยาว/สูง/ความหนาเหล็กฉากได้โดยไม่ทำให้เหล็กหรือหัวสกรูบิดเบี้ยว
- **คำสั่งรันสร้างป้ายลง SketchUp**:
  ```powershell
  python scripts/run_sketchup_mcp.py --file scripts/create_motta_lightbox_sign.rb
  ```
