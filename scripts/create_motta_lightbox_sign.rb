# encoding: utf-8
# ==============================================================================
# Sign Skill V1.0.0 — Motta Standalone Acrylic Light Box Sign Dynamic Component
# SKU: MT-SIGN-LB-01_Motta_LightBox
# - กล่องไฟอะคริลิคกลวง 6 ด้าน (ปรับกว้าง ลึก สูง และความหนาแผ่นอะคริลิคได้อิสระ)
# - โลโก้ Motta 3D อะคริลิคนูน (ปรับความหนา สัดส่วน ตำแหน่ง และเลือก 1 ด้าน / 2 ด้านได้)
# - เหล็กฉาก 2 รูเจาะทั้ง 2 ฝั่งด้านหลังป้าย (ปรับกว้าง ยาว สูง หนา และระยะร่นได้ทั้งหมด)
# ==============================================================================
require 'sketchup.rb'
require 'json'

module MottaSignStandard
  DC_DICT = 'dynamic_attributes'.freeze

  GROUP_COLORS = {
    'g01' => '#111827', # 1. ข้อมูลป้าย
    'g02' => '#0044AA', # 2. ขนาดและความหนาแผ่นอะคริลิคกล่องไฟ
    'g03' => '#991B1B', # 3. โลโก้ Motta อะคริลิค 3D
    'g04' => '#006644', # 4. เหล็กฉากยึดหลังป้าย (2 รูเจาะ)
    'g05' => '#0C5E75'  # 5. วัสดุและสรุปสเปก
  }.freeze

  def self.ensure_materials(model)
    mats = model.materials
    palette = {
      'MT_Lightbox_Wine' => [113, 52, 72, 0.85],   # อะคริลิคไวน์แดงโปร่งแสง Motta
      'MT_Logo_White'    => [255, 255, 255],       # โลโก้ Motta อะคริลิคสีขาว LED 5500K
      'MT_Acrylic_Pink'  => [255, 85, 165, 0.55],  # อะคริลิคชมพูโปร่งแสง
      'MT_Acrylic_White' => [250, 250, 252, 0.70], # อะคริลิคขาวนมโปร่งแสง
      'MT_Outlet_Box'    => [110, 118, 128],       # เหล็กฉากชุบซิงค์สีเทา
      'MT_Metal_Black'   => [42, 42, 45],          # หัวสกรู / เหล็กสีดำ
      'MT_Ext_Silver'    => [196, 200, 206]        # สีเงินมาตรฐาน
    }
    palette.each do |name, spec|
      m = mats[name] || mats.add(name)
      m.color = Sketchup::Color.new(spec[0], spec[1], spec[2])
      m.alpha = spec[3] if spec[3]
    end
  end

  def self.init_dc(defn, display_name)
    defn.set_attribute(DC_DICT, '_formatversion', 1.0)
    defn.set_attribute(DC_DICT, '_has_movetool_behaviors', 0.0)
    defn.set_attribute(DC_DICT, '_lengthunits', 'CENTIMETERS')
    defn.set_attribute(DC_DICT, '_name', display_name)
    defn.set_attribute(DC_DICT, 'name', display_name)
  end

  def self.set_attr(defn, key, value, opts = {})
    k = key.downcase
    defn.set_attribute(DC_DICT, k, value)
    defn.set_attribute(DC_DICT, "_#{k}_label", opts[:label] || k)
    if opts[:formlabel]
      fl = opts[:formlabel]
      color = opts[:color] || GROUP_COLORS[k[0, 3]]
      fl = "<font color=\"#{color}\">#{fl}</font>" if color && !fl.include?('<font')
      defn.set_attribute(DC_DICT, "_#{k}_formlabel", fl)
    end
    defn.set_attribute(DC_DICT, "_#{k}_access", opts[:access] || 'NONE')
    defn.set_attribute(DC_DICT, "_#{k}_units", opts[:units] || 'FLOAT')
    defn.set_attribute(DC_DICT, "_#{k}_options", opts[:options]) if opts[:options]
    if opts[:formula]
      defn.set_attribute(DC_DICT, "_#{k}_formula", opts[:formula])
      defn.set_attribute(DC_DICT, "_#{k}_formulaunits", opts[:formulaunits] || opts[:units] || 'FLOAT')
    end
  end

  def self.set_group_header(defn, key, title)
    color = GROUP_COLORS[key.downcase[0, 3]] || '#111827'
    set_attr(defn, key, '━━━━━━━━━━━━━━━━━━',
             access: 'VIEW', units: 'STRING',
             formlabel: "<font color=\"#{color}\"><b>■ 【 #{title} 】</b></font>")
  end

  def self.set_geom(target, key, value_cm, formula)
    k = key.downcase
    target.set_attribute(DC_DICT, k, value_cm.cm.to_f)
    target.set_attribute(DC_DICT, "_#{k}_label", key)
    target.set_attribute(DC_DICT, "_#{k}_access", 'NONE')
    target.set_attribute(DC_DICT, "_#{k}_units", 'CENTIMETERS')
    target.set_attribute(DC_DICT, "_#{k}_formula", formula)
    target.set_attribute(DC_DICT, "_#{k}_formulaunits", 'CENTIMETERS')
  end

  def self.add_box(entities, w_cm, d_cm, h_cm)
    w = [w_cm, 0.05].max.cm
    d = [d_cm, 0.05].max.cm
    h = [h_cm, 0.05].max.cm
    pts = [
      Geom::Point3d.new(0, 0, 0),
      Geom::Point3d.new(w, 0, 0),
      Geom::Point3d.new(w, d, 0),
      Geom::Point3d.new(0, d, 0)
    ]
    face = entities.add_face(pts)
    face.reverse! if face.normal.z < 0
    face.pushpull(h)
  end

  def self.create_part(model, parent_defn, cfg)
    part_defn = model.definitions.add(cfg[:def_name])
    add_box(part_defn.entities, cfg[:w], cfg[:d], cfg[:h])
    init_dc(part_defn, cfg[:def_name])

    if cfg[:part_code]
      set_attr(part_defn, 'p01_part_code',  cfg[:part_code],  access: 'VIEW', units: 'STRING', formlabel: 'Part Code')
      set_attr(part_defn, 'p02_part_group', cfg[:part_group], access: 'VIEW', units: 'STRING', formlabel: 'Part Group')
      set_attr(part_defn, 'p03_material',   cfg[:grain_dir],  access: 'VIEW', units: 'STRING', formlabel: 'Material')
    end

    set_geom(part_defn, 'X',    cfg[:x], cfg[:fx])
    set_geom(part_defn, 'Y',    cfg[:y], cfg[:fy])
    set_geom(part_defn, 'Z',    cfg[:z], cfg[:fz])
    set_geom(part_defn, 'LenX', cfg[:w], cfg[:fw])
    set_geom(part_defn, 'LenY', cfg[:d], cfg[:fd])
    set_geom(part_defn, 'LenZ', cfg[:h], cfg[:fh])

    set_attr(part_defn, 'material', cfg[:mat] || '', access: 'NONE', units: 'STRING', formula: cfg[:fmat]) if cfg[:fmat]
    set_attr(part_defn, 'hidden', cfg[:hidden] || 0, access: 'NONE', units: 'BOOLEAN', formula: cfg[:fhidden]) if cfg[:fhidden]

    tr = Geom::Transformation.new(Geom::Point3d.new(cfg[:x].cm, cfg[:y].cm, cfg[:z].cm))
    inst = parent_defn.entities.add_instance(part_defn, tr)
    inst.name = cfg[:inst_name]
    inst.material = model.materials[cfg[:mat]] if cfg[:mat] && model.materials[cfg[:mat]]
    inst.hidden = (cfg[:hidden] == 1)
    inst
  end

  def self.load_motta_logo_loops
    candidates = [
      File.expand_path('../assets/motta_logo_loops.json', __FILE__),
      'C:/Users/Palm/.gemini/config/skills/Sign/assets/motta_logo_loops.json',
      'C:/Users/Palm/.gemini/config/skills/banstd-skill-v1/assets/motta_logo_loops.json'
    ]
    path = candidates.find { |p| File.exist?(p) }
    return nil unless path
    JSON.parse(File.read(path, encoding: 'UTF-8'))
  end

  def self.add_motta_logo_geometry(entities, depth_cm = 0.3, flip_x: false)
    data = load_motta_logo_loops
    unless data && data['shapes']
      add_box(entities, 40.887, depth_cm, 8.156)
      return [40.887, 8.156]
    end
    w0 = data['w_cm'].to_f
    h0 = data['h_cm'].to_f
    px = lambda { |u| flip_x ? (w0 - u.to_f) : u.to_f }
    data['shapes'].each do |sh|
      grp = entities.add_group
      gents = grp.entities
      outer_pts = sh['outer'].map { |u, v| Geom::Point3d.new(px.call(u).cm, 0, v.to_f.cm) }
      outer_face = gents.add_face(outer_pts)
      next unless outer_face && outer_face.valid?

      (sh['holes'] || []).each do |h_pts_raw|
        h_pts = h_pts_raw.map { |u, v| Geom::Point3d.new(px.call(u).cm, 0, v.to_f.cm) }
        next if h_pts.size < 3
        before_f = gents.grep(Sketchup::Face)
        edges = []
        h_pts.each_with_index do |p1, idx|
          p2 = h_pts[(idx + 1) % h_pts.size]
          next if p1.distance(p2) < 0.001
          e = gents.add_line(p1, p2)
          edges << e if e && e.valid?
        end
        edges.first.find_faces if edges.first && edges.first.valid?
        new_f = gents.grep(Sketchup::Face) - before_f
        hole_f = new_f.min_by(&:area)
        hole_f.erase! if hole_f && hole_f.valid?
      end

      gents.grep(Sketchup::Face).each do |f|
        next unless f.valid?
        f.reverse! if f.normal.y < 0
        f.pushpull(depth_cm.cm)
      end
      grp.explode
    end
    [w0, h0]
  end

  def self.add_screw_cylinder(entities, axis_sym, r_cm = 0.25, h_cm = 0.16)
    dir = axis_sym == :pos_z ? Geom::Vector3d.new(0, 0, 1) : Geom::Vector3d.new(0, -1, 0)
    pt  = axis_sym == :pos_z ? Geom::Point3d.new(r_cm.cm, r_cm.cm, 0) : Geom::Point3d.new(r_cm.cm, h_cm.cm, r_cm.cm)
    c_edges = entities.add_circle(pt, dir, r_cm.cm, 12)
    cf = entities.add_face(c_edges)
    if cf && cf.valid?
      cf.reverse! if cf.normal.dot(dir) < 0
      cf.pushpull(h_cm.cm)
    end
  end

  # สร้างเหล็กฉาก 2 รูเจาะแบบ Parametric (ปรับกว้าง w / ขานอน ly / ขาตั้ง lz / หนา t ได้โดยสกรูและเหล็กไม่บิด)
  def self.create_parametric_l_bracket(model, parent_defn, cfg)
    bkt_defn = model.definitions.add(cfg[:def_name])
    init_dc(bkt_defn, cfg[:def_name])

    set_attr(bkt_defn, 'p01_part_code',  cfg[:part_code], access: 'VIEW', units: 'STRING', formlabel: 'Part Code')
    set_attr(bkt_defn, 'p02_part_group', 'HARDWARE',      access: 'VIEW', units: 'STRING', formlabel: 'Part Group')
    set_attr(bkt_defn, 'p03_material',   'STEEL L-BRACKET 2-HOLE', access: 'VIEW', units: 'STRING', formlabel: 'Hardware')

    set_attr(bkt_defn, 'd_w',  cfg[:w],  access: 'NONE', units: 'FLOAT', formula: "(#{cfg[:fw]}) + 0")
    set_attr(bkt_defn, 'd_ly', cfg[:ly], access: 'NONE', units: 'FLOAT', formula: "(#{cfg[:fly]}) + 0")
    set_attr(bkt_defn, 'd_lz', cfg[:lz], access: 'NONE', units: 'FLOAT', formula: "(#{cfg[:flz]}) + 0")
    set_attr(bkt_defn, 'd_t',  cfg[:t],  access: 'NONE', units: 'FLOAT', formula: "(#{cfg[:ft]}) + 0")
    mat_b = cfg[:mat] || 'MT_Outlet_Box'
    set_attr(bkt_defn, 'm_bkt', mat_b, access: 'NONE', units: 'STRING', formula: cfg[:fmat] || '"MT_Outlet_Box"')

    set_geom(bkt_defn, 'X', cfg[:x], cfg[:fx])
    set_geom(bkt_defn, 'Y', cfg[:y], cfg[:fy])
    set_geom(bkt_defn, 'Z', cfg[:z], cfg[:fz])
    set_attr(bkt_defn, 'hidden', cfg[:hidden] || 0, access: 'NONE', units: 'BOOLEAN', formula: cfg[:fhidden])

    w = cfg[:w]; ly = cfg[:ly]; lz = cfg[:lz]; t = cfg[:t]
    # ขานอน (Y = 0..ly, Z = 0..t)
    create_part(model, bkt_defn, {
      def_name: "#{cfg[:def_name]}_Horiz", inst_name: 'Flange_Horiz',
      x: 0.0, y: 0.0, z: 0.0, w: w, d: ly, h: t,
      fx: '0', fy: '0', fz: '0',
      fw: 'Parent!d_w', fd: 'Parent!d_ly', fh: 'Parent!d_t',
      mat: mat_b, fmat: 'Parent!m_bkt'
    })
    # ขาตั้ง (Y = ly-t..ly, Z = t..lz)
    create_part(model, bkt_defn, {
      def_name: "#{cfg[:def_name]}_Vert", inst_name: 'Flange_Vert',
      x: 0.0, y: ly - t, z: t, w: w, d: t, h: [lz - t, 0.2].max,
      fx: '0', fy: 'Parent!d_ly - Parent!d_t', fz: 'Parent!d_t',
      fw: 'Parent!d_w', fd: 'Parent!d_t', fh: 'LARGEST(0.2, Parent!d_lz - Parent!d_t)',
      mat: mat_b, fmat: 'Parent!m_bkt'
    })
    # สกรู 2 ตัวบนขานอน + 2 ตัวบนขาตั้ง (ขนาดคงที่ Ø0.5 cm ไม่ยืดเมื่อปรับขนาดเหล็กฉาก)
    r_scr = 0.25; h_scr = 0.16; d_scr = r_scr * 2.0
    [[1, 0.28], [2, 0.72]].each do |idx, frac|
      # สกรูขานอน (ชี้ขึ้น +Z)
      sh_name = "#{cfg[:def_name]}_ScrH#{idx}"
      sh_defn = model.definitions.add(sh_name)
      add_screw_cylinder(sh_defn.entities, :pos_z, r_scr, h_scr)
      init_dc(sh_defn, sh_name)
      sx = (w * frac) - r_scr
      sy = (ly * 0.42) - r_scr
      set_geom(sh_defn, 'X',    sx,    "(Parent!d_w * #{frac}) - #{r_scr}")
      set_geom(sh_defn, 'Y',    sy,    "(Parent!d_ly * 0.42) - #{r_scr}")
      set_geom(sh_defn, 'Z',    t,     'Parent!d_t')
      set_geom(sh_defn, 'LenX', d_scr, d_scr.to_s)
      set_geom(sh_defn, 'LenY', d_scr, d_scr.to_s)
      set_geom(sh_defn, 'LenZ', h_scr, h_scr.to_s)
      set_attr(sh_defn, 'material', 'MT_Metal_Black', access: 'NONE', units: 'STRING', formula: '"MT_Metal_Black"')
      si = bkt_defn.entities.add_instance(sh_defn, Geom::Transformation.new(Geom::Point3d.new(sx.cm, sy.cm, t.cm)))
      si.name = "Screw_H#{idx}"
      si.material = model.materials['MT_Metal_Black']

      # สกรูขาตั้ง (ชี้ไปทาง -Y)
      sv_name = "#{cfg[:def_name]}_ScrV#{idx}"
      sv_defn = model.definitions.add(sv_name)
      add_screw_cylinder(sv_defn.entities, :neg_y, r_scr, h_scr)
      init_dc(sv_defn, sv_name)
      svy = ly - t - h_scr
      svz = (lz * 0.60) - r_scr
      set_geom(sv_defn, 'X',    sx,    "(Parent!d_w * #{frac}) - #{r_scr}")
      set_geom(sv_defn, 'Y',    svy,   "Parent!d_ly - Parent!d_t - #{h_scr}")
      set_geom(sv_defn, 'Z',    svz,   "(Parent!d_lz * 0.60) - #{r_scr}")
      set_geom(sv_defn, 'LenX', d_scr, d_scr.to_s)
      set_geom(sv_defn, 'LenY', h_scr, h_scr.to_s)
      set_geom(sv_defn, 'LenZ', d_scr, d_scr.to_s)
      set_attr(sv_defn, 'material', 'MT_Metal_Black', access: 'NONE', units: 'STRING', formula: '"MT_Metal_Black"')
      svi = bkt_defn.entities.add_instance(sv_defn, Geom::Transformation.new(Geom::Point3d.new(sx.cm, svy.cm, svz.cm)))
      svi.name = "Screw_V#{idx}"
      svi.material = model.materials['MT_Metal_Black']
    end

    tr = Geom::Transformation.new(Geom::Point3d.new(cfg[:x].cm, cfg[:y].cm, cfg[:z].cm))
    inst = parent_defn.entities.add_instance(bkt_defn, tr)
    inst.name = cfg[:inst_name]
    inst.hidden = (cfg[:hidden] == 1)
    inst
  end

  def self.build_motta_lightbox_sign(replace_existing: true)
    model = Sketchup.active_model
    unless model
      UI.messagebox('ไม่พบไฟล์ SketchUp ที่เปิดอยู่')
      return
    end

    model.start_operation('Create MT-SIGN-LB-01 Motta Light Box Sign v1.0', true)
    begin
      ensure_materials(model)

      place_tr = nil
      if replace_existing
        old_insts = model.active_entities.grep(Sketchup::ComponentInstance).select do |e|
          e.name.start_with?('MT-SIGN-LB-01') || e.definition.name.start_with?('MT-SIGN-LB-01')
        end
        unless old_insts.empty?
          place_tr = old_insts.first.transformation
          old_insts.each { |e| e.erase! if e.valid? }
        end
      end
      unless place_tr
        cab = model.active_entities.grep(Sketchup::ComponentInstance).find { |e| e.definition.name.start_with?('MT-CAB-SH-01') }
        if cab
          # วางข้างตู้ด้านขวา (ห่างจากตู้ 160 cm บนพื้น Z = 0) เพื่อหยิบใช้งาน/ตรวจสอบแยกสะดวก
          pt0 = cab.transformation * Geom::Point3d.new(165.cm, 0, 0)
          place_tr = Geom::Transformation.new(pt0)
        else
          bb = model.bounds
          pt0 = bb.empty? ? ORIGIN : Geom::Point3d.new(bb.max.x + 80.cm, 0, 0)
          place_tr = Geom::Transformation.new(pt0)
        end
      end

      # ค่าตั้งต้น (cm)
      w_def     = 60.0
      d_def     = 5.0
      h_def     = 12.5
      acr_t_def = 0.3
      lg_t_def  = 0.3
      lg_pct    = 68.0
      bkt_w     = 4.0
      bkt_ly    = 2.5
      bkt_lz    = 3.0
      bkt_t     = 0.3
      bkt_in    = 5.0

      parent_defn = model.definitions.add('MT-SIGN-LB-01_Motta_LightBox')
      init_dc(parent_defn, 'MT-SIGN-LB-01 ป้ายกล่องไฟอะคริลิค Motta')

      yn_opts = '&ไม่มี (No)=0&มี (Yes)=1&'

      # 1. ข้อมูลป้าย (g01_*)
      set_group_header(parent_defn, 'g01_00_hdr', '1. ข้อมูลป้าย (Sign SKU)')
      set_attr(parent_defn, 'g01_01_sku', "MT-SIGN-LB-01-W#{w_def.round}",
               access: 'VIEW', units: 'STRING', formlabel: '1.1 รหัสป้าย (SKU)',
               formula: 'CONCATENATE("MT-SIGN-LB-01-W", ROUND(g02_01_width, 0))')
      set_attr(parent_defn, 'g01_02_name', "ป้ายกล่องไฟอะคริลิค Motta #{w_def.round}x#{d_def.round}x#{h_def.round(1)} cm",
               access: 'VIEW', units: 'STRING', formlabel: '1.2 ชื่อป้าย',
               formula: 'CONCATENATE("ป้ายกล่องไฟอะคริลิค Motta ", ROUND(g02_01_width, 0), "x", ROUND(g02_02_depth, 1), "x", ROUND(g02_03_height, 1), " cm")')

      # 2. ขนาดและความหนาแผ่นอะคริลิคกล่องไฟ (g02_*)
      set_group_header(parent_defn, 'g02_00_hdr', '2. ขนาดและความหนาแผ่นอะคริลิคกล่องไฟ')
      set_attr(parent_defn, 'g02_01_width',  w_def,     access: 'TEXTBOX', units: 'FLOAT', formlabel: '2.1 ความกว้างป้าย W (cm)')
      set_attr(parent_defn, 'g02_02_depth',  d_def,     access: 'TEXTBOX', units: 'FLOAT', formlabel: '2.2 ความลึกกล่องไฟ D (cm)')
      set_attr(parent_defn, 'g02_03_height', h_def,     access: 'TEXTBOX', units: 'FLOAT', formlabel: '2.3 ความสูงป้าย H (cm)')
      set_attr(parent_defn, 'g02_04_acr_t',  acr_t_def, access: 'TEXTBOX', units: 'FLOAT', formlabel: '2.4 ความหนาแผ่นอะคริลิคกล่องไฟ (cm)')
      bot_opts = '&ปิดทึบ 6 ด้าน (Closed)=1&เปิดใต้กล่องร้อยสายไฟ (Open Bottom)=0&'
      set_attr(parent_defn, 'g02_05_closed_bot', 1, access: 'LIST', units: 'FLOAT', options: bot_opts,
               formlabel: '2.5 แผ่นปิดใต้กล่องไฟ')

      # 3. โลโก้ Motta อะคริลิค 3D (g03_*)
      set_group_header(parent_defn, 'g03_00_hdr', '3. โลโก้ Motta อะคริลิค 3D')
      logo_opts = '&ไม่มี (No)=0&ด้านหน้า (+Y)=1&ทั้ง 2 ด้าน (หน้า-หลัง)=2&'
      set_attr(parent_defn, 'g03_01_logo_mode', 1,        access: 'LIST',    units: 'FLOAT', options: logo_opts, formlabel: '3.1 ตำแหน่งโลโก้ Motta')
      set_attr(parent_defn, 'g03_02_logo_t',    lg_t_def, access: 'TEXTBOX', units: 'FLOAT', formlabel: '3.2 ความหนานูนโลโก้ Motta (cm)')
      set_attr(parent_defn, 'g03_03_logo_pct',  lg_pct,   access: 'TEXTBOX', units: 'FLOAT', formlabel: '3.3 สัดส่วนขนาดโลโก้เทียบกล่องไฟ (%)')
      set_attr(parent_defn, 'g03_04_logo_ox',   0.0,      access: 'TEXTBOX', units: 'FLOAT', formlabel: '3.4 เลื่อนตำแหน่งโลโก้ซ้าย-ขวา (cm)')
      set_attr(parent_defn, 'g03_05_logo_oz',   0.0,      access: 'TEXTBOX', units: 'FLOAT', formlabel: '3.5 เลื่อนตำแหน่งโลโก้ขึ้น-ลง (cm)')

      # 4. เหล็กฉากยึดหลังป้าย 2 รูเจาะ (g04_*)
      set_group_header(parent_defn, 'g04_00_hdr', '4. เหล็กฉากยึดหลังป้าย (2 รูเจาะ)')
      set_attr(parent_defn, 'g04_01_bkt_on',    1,      access: 'LIST',    units: 'FLOAT', options: yn_opts, formlabel: '4.1 เหล็กฉาก 2 รูเจาะยึดหลังป้าย (ซ้าย-ขวา)')
      set_attr(parent_defn, 'g04_02_bkt_w',     bkt_w,  access: 'TEXTBOX', units: 'FLOAT', formlabel: '4.2 ความกว้างเหล็กฉาก (cm)')
      set_attr(parent_defn, 'g04_03_bkt_ly',    bkt_ly, access: 'TEXTBOX', units: 'FLOAT', formlabel: '4.3 ความยาวขานอนยึดคาน (cm)')
      set_attr(parent_defn, 'g04_04_bkt_lz',    bkt_lz, access: 'TEXTBOX', units: 'FLOAT', formlabel: '4.4 ความสูงขาตั้งยึดหลังป้าย (cm)')
      set_attr(parent_defn, 'g04_05_bkt_t',     bkt_t,  access: 'TEXTBOX', units: 'FLOAT', formlabel: '4.5 ความหนาเหล็กฉาก (cm)')
      set_attr(parent_defn, 'g04_06_bkt_inset', bkt_in, access: 'TEXTBOX', units: 'FLOAT', formlabel: '4.6 ระยะร่นเหล็กฉากจากขอบซ้าย-ขวา (cm)')

      # 5. วัสดุและสรุปสเปก (g05_*)
      set_group_header(parent_defn, 'g05_00_hdr', '5. วัสดุและสรุปสเปก')
      set_attr(parent_defn, 'g05_01_mat_box',  'MT_Lightbox_Wine', access: 'TEXTBOX', units: 'STRING', formlabel: '5.1 รหัสสีแผ่นอะคริลิคกล่องไฟ')
      set_attr(parent_defn, 'g05_02_mat_logo', 'MT_Logo_White',    access: 'TEXTBOX', units: 'STRING', formlabel: '5.2 รหัสสีโลโก้ Motta (LED)')
      set_attr(parent_defn, 'g05_03_mat_bkt',  'MT_Outlet_Box',    access: 'TEXTBOX', units: 'STRING', formlabel: '5.3 รหัสสีเหล็กฉากยึดป้าย')
      set_attr(parent_defn, 'g05_04_summary',  '60x5x12.5 cm (อะคริลิค 3 มม.) | โลโก้หน้า หนา 3 มม. | เหล็กฉาก 2 ตัว',
               access: 'VIEW', units: 'STRING', formlabel: '5.4 สรุปสเปกป้าย Light Box',
               formula: 'CONCATENATE(ROUND(z01_w, 1), "x", ROUND(z02_d, 1), "x", ROUND(z03_h, 1), " cm (อะคริลิค ", ROUND(z04_acr_t * 10, 1), " มม.)", z14_lbl_logo, z15_lbl_bkt)')

      # ตัวแปรคำนวณภายใน (z01_..z15_)
      w0_logo = 40.887; h0_logo = 8.156
      lg_s_init = [(w_def * (lg_pct / 100.0)) / w0_logo, (h_def * (lg_pct / 100.0)) / h0_logo].min.round(4)
      set_attr(parent_defn, 'z01_w',     w_def,     access: 'NONE', units: 'FLOAT', formula: 'LARGEST(10.0, g02_01_width)')
      set_attr(parent_defn, 'z02_d',     d_def,     access: 'NONE', units: 'FLOAT', formula: 'LARGEST(1.5, g02_02_depth)')
      set_attr(parent_defn, 'z03_h',     h_def,     access: 'NONE', units: 'FLOAT', formula: 'LARGEST(4.0, g02_03_height)')
      set_attr(parent_defn, 'z04_acr_t', acr_t_def, access: 'NONE', units: 'FLOAT',
               formula: 'LARGEST(0.15, SMALLEST(1.5, SMALLEST(z02_d / 3.0, z03_h / 3.0), g02_04_acr_t))')
      set_attr(parent_defn, 'z05_lg_t',  lg_t_def,  access: 'NONE', units: 'FLOAT', formula: 'LARGEST(0.1, SMALLEST(3.0, g03_02_logo_t))')
      set_attr(parent_defn, 'z06_lg_s',  lg_s_init, access: 'NONE', units: 'FLOAT',
               formula: 'LARGEST(0.1, SMALLEST((z01_w * LARGEST(15, SMALLEST(95, g03_03_logo_pct)) / 100.0) / 40.887, (z03_h * LARGEST(15, SMALLEST(95, g03_03_logo_pct)) / 100.0) / 8.156))')
      set_attr(parent_defn, 'z07_bkt_w',  bkt_w,  access: 'NONE', units: 'FLOAT', formula: 'LARGEST(2.0, SMALLEST(z01_w / 3.0, g04_02_bkt_w))')
      set_attr(parent_defn, 'z08_bkt_ly', bkt_ly, access: 'NONE', units: 'FLOAT', formula: 'LARGEST(1.5, SMALLEST(15.0, g04_03_bkt_ly))')
      set_attr(parent_defn, 'z09_bkt_lz', bkt_lz, access: 'NONE', units: 'FLOAT', formula: 'LARGEST(1.5, SMALLEST(z03_h, g04_04_bkt_lz))')
      set_attr(parent_defn, 'z10_bkt_t',  bkt_t,  access: 'NONE', units: 'FLOAT', formula: 'LARGEST(0.15, SMALLEST(1.0, g04_05_bkt_t))')
      set_attr(parent_defn, 'z11_bkt_in', bkt_in, access: 'NONE', units: 'FLOAT',
               formula: 'LARGEST(0.0, SMALLEST((z01_w / 2.0) - z07_bkt_w - 0.5, g04_06_bkt_inset))')
      set_attr(parent_defn, 'z12_lg_f', 1, access: 'NONE', units: 'FLOAT', formula: 'IF(g03_01_logo_mode>=1, 1, 0)')
      set_attr(parent_defn, 'z13_lg_b', 0, access: 'NONE', units: 'FLOAT', formula: 'IF(g03_01_logo_mode=2, 1, 0)')
      set_attr(parent_defn, 'z14_lbl_logo', ' | โลโก้หน้า หนา 3 มม.', access: 'NONE', units: 'STRING',
               formula: 'IF(g03_01_logo_mode=2, CONCATENATE(" | โลโก้ 2 ด้าน หนา ", ROUND(z05_lg_t * 10, 1), " มม."), IF(g03_01_logo_mode=1, CONCATENATE(" | โลโก้หน้า หนา ", ROUND(z05_lg_t * 10, 1), " มม."), " | ไม่มีโลโก้"))')
      set_attr(parent_defn, 'z15_lbl_bkt', ' | เหล็กฉาก 2 ตัว', access: 'NONE', units: 'STRING',
               formula: 'IF(g04_01_bkt_on=1, " | เหล็กฉาก 2 ตัว", "")')

      # ========================================================================
      # 1. กล่องไฟอะคริลิคกลวง 6 แผ่น (ความหนาแผ่นอะคริลิคจริงปรับได้ผ่าน g02_04_acr_t)
      # ========================================================================
      # แผ่นหน้า (+Y = d-t..d)
      create_part(model, parent_defn, {
        def_name: 'MT-SIGN-LB-01_Box_Front', inst_name: 'Box_Front',
        part_code: 'S01-BOX-FRONT', part_group: 'ACRYLIC', grain_dir: 'ACRYLIC SHEET',
        x: 0.0, y: d_def - acr_t_def, z: 0.0, w: w_def, d: acr_t_def, h: h_def,
        fx: '0', fy: 'Parent!z02_d - Parent!z04_acr_t', fz: '0',
        fw: 'Parent!z01_w', fd: 'Parent!z04_acr_t', fh: 'Parent!z03_h',
        mat: 'MT_Lightbox_Wine', fmat: 'Parent!g05_01_mat_box'
      })
      # แผ่นหลัง (Y = 0..t)
      create_part(model, parent_defn, {
        def_name: 'MT-SIGN-LB-01_Box_Back', inst_name: 'Box_Back',
        part_code: 'S02-BOX-BACK', part_group: 'ACRYLIC', grain_dir: 'ACRYLIC SHEET',
        x: 0.0, y: 0.0, z: 0.0, w: w_def, d: acr_t_def, h: h_def,
        fx: '0', fy: '0', fz: '0',
        fw: 'Parent!z01_w', fd: 'Parent!z04_acr_t', fh: 'Parent!z03_h',
        mat: 'MT_Lightbox_Wine', fmat: 'Parent!g05_01_mat_box'
      })
      # แผ่นบน (Y = t..d-t, Z = h-t..h)
      create_part(model, parent_defn, {
        def_name: 'MT-SIGN-LB-01_Box_Top', inst_name: 'Box_Top',
        part_code: 'S03-BOX-TOP', part_group: 'ACRYLIC', grain_dir: 'ACRYLIC SHEET',
        x: 0.0, y: acr_t_def, z: h_def - acr_t_def, w: w_def, d: d_def - (2.0 * acr_t_def), h: acr_t_def,
        fx: '0', fy: 'Parent!z04_acr_t', fz: 'Parent!z03_h - Parent!z04_acr_t',
        fw: 'Parent!z01_w', fd: 'LARGEST(0.2, Parent!z02_d - (2 * Parent!z04_acr_t))', fh: 'Parent!z04_acr_t',
        mat: 'MT_Lightbox_Wine', fmat: 'Parent!g05_01_mat_box'
      })
      # แผ่นล่าง (Y = t..d-t, Z = 0..t — เปิด/ปิดได้สำหรับช่องร้อยสายไฟ)
      create_part(model, parent_defn, {
        def_name: 'MT-SIGN-LB-01_Box_Bot', inst_name: 'Box_Bot',
        part_code: 'S04-BOX-BOT', part_group: 'ACRYLIC', grain_dir: 'ACRYLIC SHEET',
        x: 0.0, y: acr_t_def, z: 0.0, w: w_def, d: d_def - (2.0 * acr_t_def), h: acr_t_def,
        fx: '0', fy: 'Parent!z04_acr_t', fz: '0',
        fw: 'Parent!z01_w', fd: 'LARGEST(0.2, Parent!z02_d - (2 * Parent!z04_acr_t))', fh: 'Parent!z04_acr_t',
        mat: 'MT_Lightbox_Wine', fmat: 'Parent!g05_01_mat_box',
        hidden: 0, fhidden: 'IF(Parent!g02_05_closed_bot=1, 0, 1)'
      })
      # แผ่นข้างซ้าย-ขวา (ระหว่างแผ่นหน้า-หลัง และแผ่นบน-ล่าง ไม่มีรอยทับ)
      [[:L, 0.0, '0'], [:R, w_def - acr_t_def, 'Parent!z01_w - Parent!z04_acr_t']].each do |stag, sx0, fsx|
        create_part(model, parent_defn, {
          def_name: "MT-SIGN-LB-01_Box_Side_#{stag}", inst_name: "Box_Side_#{stag}",
          part_code: "S05-BOX-SIDE-#{stag}", part_group: 'ACRYLIC', grain_dir: 'ACRYLIC SHEET',
          x: sx0, y: acr_t_def, z: acr_t_def, w: acr_t_def, d: d_def - (2.0 * acr_t_def), h: h_def - (2.0 * acr_t_def),
          fx: fsx, fy: 'Parent!z04_acr_t', fz: 'IF(Parent!g02_05_closed_bot=1, Parent!z04_acr_t, 0)',
          fw: 'Parent!z04_acr_t',
          fd: 'LARGEST(0.2, Parent!z02_d - (2 * Parent!z04_acr_t))',
          fh: 'LARGEST(0.5, Parent!z03_h - IF(Parent!g02_05_closed_bot=1, 2 * Parent!z04_acr_t, Parent!z04_acr_t))',
          mat: 'MT_Lightbox_Wine', fmat: 'Parent!g05_01_mat_box'
        })
      end

      # ========================================================================
      # 2. โลโก้ Motta อะคริลิคนูน 3D (หน้า +Y และหลัง -Y)
      # ========================================================================
      [[:Front, false, d_def, 'Parent!z02_d', 1, 'IF(Parent!z12_lg_f=1, 0, 1)'],
       [:Back,  true,  -lg_t_def, '-Parent!z05_lg_t', 0, 'IF(Parent!z13_lg_b=1, 0, 1)']].each do |ltag, flip, ly0, fly, lon, fhid|
        lg_name = "MT-SIGN-LB-01_Logo_#{ltag}"
        lg_defn = model.definitions.add(lg_name)
        w0, h0 = add_motta_logo_geometry(lg_defn.entities, lg_t_def, flip_x: flip)
        init_dc(lg_defn, lg_name)
        set_attr(lg_defn, 'p01_part_code',  "S06-LOGO-#{ltag.to_s.upcase[0]}", access: 'VIEW', units: 'STRING', formlabel: 'Part Code')
        set_attr(lg_defn, 'p02_part_group', 'ACRYLIC LOGO', access: 'VIEW', units: 'STRING', formlabel: 'Part Group')
        lw_i = w0 * lg_s_init; lh_i = h0 * lg_s_init
        lx_i = (w_def - lw_i) / 2.0; lz_i = (h_def - lh_i) / 2.0
        set_geom(lg_defn, 'X',    lx_i,     "((Parent!z01_w - (#{w0.round(3)} * Parent!z06_lg_s)) / 2) + Parent!g03_04_logo_ox")
        set_geom(lg_defn, 'Y',    ly0,      fly)
        set_geom(lg_defn, 'Z',    lz_i,     "((Parent!z03_h - (#{h0.round(3)} * Parent!z06_lg_s)) / 2) + Parent!g03_05_logo_oz")
        set_geom(lg_defn, 'LenX', lw_i,     "#{w0.round(3)} * Parent!z06_lg_s")
        set_geom(lg_defn, 'LenY', lg_t_def, 'Parent!z05_lg_t')
        set_geom(lg_defn, 'LenZ', lh_i,     "#{h0.round(3)} * Parent!z06_lg_s")
        set_attr(lg_defn, 'material', 'MT_Logo_White', access: 'NONE', units: 'STRING', formula: 'Parent!g05_02_mat_logo')
        set_attr(lg_defn, 'hidden', lon == 1 ? 0 : 1, access: 'NONE', units: 'BOOLEAN', formula: fhid)
        li = parent_defn.entities.add_instance(lg_defn, Geom::Transformation.new(Geom::Point3d.new(lx_i.cm, ly0.cm, lz_i.cm)))
        li.name = "Logo_Motta_#{ltag}"
        li.material = model.materials['MT_Logo_White']
        li.hidden = (lon != 1)
      end

      # ========================================================================
      # 3. เหล็กฉาก 2 รูเจาะทั้ง 2 ฝั่งด้านหลังป้าย (Y = -bkt_ly..0, Z = 0..bkt_lz)
      # ========================================================================
      [[:L, bkt_in, 'Parent!z11_bkt_in'],
       [:R, w_def - bkt_in - bkt_w, 'Parent!z01_w - Parent!z11_bkt_in - Parent!z07_bkt_w']].each do |btag, bx0, fbx|
        create_parametric_l_bracket(model, parent_defn, {
          def_name: "MT-SIGN-LB-01_Bkt_#{btag}", inst_name: "Sign_Bkt_#{btag}",
          part_code: "H06-SIGN-BKT-#{btag}",
          x: bx0, y: -bkt_ly, z: 0.0,
          w: bkt_w, ly: bkt_ly, lz: bkt_lz, t: bkt_t,
          fx: fbx, fy: '-Parent!z08_bkt_ly', fz: '0',
          fw: 'Parent!z07_bkt_w', fly: 'Parent!z08_bkt_ly', flz: 'Parent!z09_bkt_lz', ft: 'Parent!z10_bkt_t',
          mat: 'MT_Outlet_Box', fmat: 'Parent!g05_03_mat_bkt',
          hidden: 0, fhidden: 'IF(Parent!g04_01_bkt_on=1, 0, 1)'
        })
      end

      sign_inst = model.active_entities.add_instance(parent_defn, place_tr)
      sign_inst.name = "MT-SIGN-LB-01-W#{w_def.round}_ป้ายกล่องไฟ_Motta"

      if defined?($dc_observers) && $dc_observers.respond_to?(:get_latest_class)
        $dc_observers.get_latest_class.redraw_with_undo(sign_inst)
      end

      model.selection.clear
      model.selection.add(sign_inst)
      model.commit_operation
      pos = place_tr.origin
      pos_cm = [pos.x.to_cm.round(1), pos.y.to_cm.round(1), pos.z.to_cm.round(1)]
      puts "✅ สร้างป้ายกล่องไฟอะคริลิค #{sign_inst.name} (Sign Skill V1.0.0) เรียบร้อยแล้วที่ #{pos_cm} cm"
      { status: 'ok', name: sign_inst.name, entity_id: sign_inst.entityID, position_cm: pos_cm }
    rescue StandardError => e
      model.abort_operation
      puts "❌ เกิดข้อผิดพลาด: #{e.message}"
      puts e.backtrace.first(5).join("\n")
      raise e
    end
  end
end

MottaSignStandard.build_motta_lightbox_sign
