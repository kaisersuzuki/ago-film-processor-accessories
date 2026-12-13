import json, re, sys, zipfile, uuid
from collections import Counter
base, stl, out, name, slot = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], int(sys.argv[5])
extra = json.loads(sys.argv[6]) if len(sys.argv) > 6 else {}   # process-key overrides, e.g. '{"enable_support": "1"}'
BX, BY = 135.0, 135.0

# --- read ASCII STL, dedupe vertices exactly
verts, idx, tris = [], {}, []
cur = []
for line in open(stl):
    p = line.split()
    if p and p[0] == 'vertex':
        key = (p[1], p[2], p[3])
        if key not in idx:
            idx[key] = len(verts); verts.append(tuple(float(v) for v in key))
        cur.append(idx[key])
        if len(cur) == 3:
            if len(set(cur)) == 3: tris.append(tuple(cur))
            cur = []
mn = [min(v[i] for v in verts) for i in range(3)]
mx = [max(v[i] for v in verts) for i in range(3)]
c = [(mn[i] + mx[i]) / 2 for i in range(3)]
H = mx[2] - mn[2]
verts = [(v[0]-c[0], v[1]-c[1], v[2]-c[2]) for v in verts]

# --- verify mesh
e = Counter()
for t in tris:
    for a, b in ((t[0],t[1]),(t[1],t[2]),(t[2],t[0])): e[(a,b)] += 1
und = Counter()
for (a,b),n in e.items(): und[tuple(sorted((a,b)))] += n
bad_und = sum(1 for n in und.values() if n != 2)
bad_dir = sum(1 for (a,b),n in e.items() if n != 1 or e.get((b,a),0) != 1)
vol = 0.0
for a,b,cc in tris:
    (x1,y1,z1),(x2,y2,z2),(x3,y3,z3) = verts[a],verts[b],verts[cc]
    vol += (x1*(y2*z3-y3*z2) - x2*(y1*z3-y3*z1) + x3*(y1*z2-y2*z1)) / 6
fx = (BX - (mx[0]-mn[0])/2, BX + (mx[0]-mn[0])/2); fy = (BY - (mx[1]-mn[1])/2, BY + (mx[1]-mn[1])/2)
print(f"verts {len(verts)} tris {len(tris)} bad_undirected {bad_und} bad_winding {bad_dir} volume {vol:.1f} mm3")
print(f"size {mx[0]-mn[0]:.2f} x {mx[1]-mn[1]:.2f} x {H:.2f}; plate x {fx[0]:.1f}-{fx[1]:.1f} y {fy[0]:.1f}-{fy[1]:.1f}")
assert bad_und == 0 and bad_dir == 0 and vol > 0
assert fx[0] > 17 and fy[0] > 16 and fx[1] < 270 and fy[1] < 270 and H <= 256

zin = zipfile.ZipFile(base)
files = {n: zin.read(n) for n in zin.namelist()}

# --- object mesh
obj = files['3D/Objects/object_1.model'].decode()
head = obj[:obj.index('<mesh>')]
mesh = ['<mesh>\n    <vertices>\n']
mesh += [f'     <vertex x="{x:.10g}" y="{y:.10g}" z="{z:.10g}"/>\n' for x,y,z in verts]
mesh.append('    </vertices>\n    <triangles>\n')
mesh += [f'     <triangle v1="{a}" v2="{b}" v3="{cc}"/>\n' for a,b,cc in tris]
mesh.append('    </triangles>\n   </mesh>\n  </object>\n </resources>\n <build/>\n</model>\n')
files['3D/Objects/object_1.model'] = (head + ''.join(mesh)).encode()

tr = f"1 0 0 0 1 0 0 0 1 {BX:.5f} {BY:.5f} {H/2:.5f}"
m = files['3D/3dmodel.model'].decode()
m = re.sub(r'(<item objectid="2"[^>]*transform=")[^"]*(")', lambda mm: mm.group(1)+tr+mm.group(2), m)
m = m.replace('<metadata name="CreationDate">2026-12-07</metadata>', '<metadata name="CreationDate">2026-12-10</metadata>')
m = m.replace('<metadata name="ModificationDate">2026-12-07</metadata>', '<metadata name="ModificationDate">2026-12-10</metadata>')
files['3D/3dmodel.model'] = m.encode()

ms = files['Metadata/model_settings.config'].decode()
ms = ms.replace('value="face"', f'value="{name}"')
ms = re.sub(r'<metadata key="extruder" value="\d+"/>', f'<metadata key="extruder" value="{slot}"/>', ms)
ms = re.sub(r'face_count="\d+"', f'face_count="{len(tris)}"', ms)
ms = re.sub(r'(source_offset_z" value=")[^"]*', lambda mm: mm.group(1)+f"{H/2:.5f}", ms)
ms = re.sub(r'(<assemble_item object_id="2" instance_id="0" transform=")[^"]*', lambda mm: mm.group(1)+tr, ms)
files['Metadata/model_settings.config'] = ms.encode()

# --- settings
cfg = json.loads(files['Metadata/project_settings.config'])
changes = {
  'enable_support': '0',                       # tunnel opens on the bed side: supports would fill it
  'sparse_infill_density': '15%',              # fit test, not a strength part
  'textured_plate_temp': ['80']*4,             # 80 C on every slot (briefing)
  'textured_plate_temp_initial_layer': ['80']*4,
  'brim_type': 'no_brim',
  'print_sequence': 'by layer',
  'enable_prime_tower': '0',
}
changes.update(extra)
for k,v in changes.items():
    assert k in cfg, k
    cfg[k] = v
cols = list(cfg['filament_colour']); cols[2] = '#1A1A1A'; cfg['filament_colour'] = cols   # slot 3 is black now
# registration check: every relied-on key must be named in different_settings_to_system
dst = [set(s.split(';')) if s else set() for s in cfg['different_settings_to_system']]
proc = list(extra) + ['enable_support','sparse_infill_density','brim_type','print_sequence','enable_prime_tower','outer_wall_speed','inner_wall_speed','wall_loops','top_shell_layers','bottom_shell_layers','sparse_infill_pattern']
fil = ['nozzle_temperature','nozzle_temperature_initial_layer','fan_min_speed','fan_max_speed','slow_down_layer_time','textured_plate_temp','textured_plate_temp_initial_layer']
missing = [k for k in proc if k not in dst[0]] + [f"slot{i}:{k}" for i in range(1,5) for k in fil if k not in dst[i]] + [k for k in ['retraction_length'] if k not in dst[5]]
for k in missing:
    if k.startswith('slot'):
        i = int(k[4]); dst[i].add(k.split(':')[1])
    elif k == 'retraction_length': dst[5].add(k)
    else: dst[0].add(k)
cfg['different_settings_to_system'] = [';'.join(sorted(s)) for s in dst]
print("registered now (were missing):", missing or "none")
for k in ['enable_support','sparse_infill_density','textured_plate_temp','nozzle_temperature','fan_min_speed','fan_max_speed','slow_down_layer_time','outer_wall_speed','inner_wall_speed','retraction_length','layer_height','wall_loops','sparse_infill_pattern','print_sequence','brim_type','enable_prime_tower']:
    print(f"  {k} = {cfg[k]}")
files['Metadata/project_settings.config'] = json.dumps(cfg, indent=4).encode()
files.pop('Metadata/plate_1.json', None)

order = ['[Content_Types].xml'] + [n for n in files if n != '[Content_Types].xml']
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for n in order: z.writestr(n, files[n])
print("wrote", out)
