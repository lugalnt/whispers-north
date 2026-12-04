from pathlib import Path
root = Path('assets/sprites/ui/playstation_qte_v1')
root.mkdir(parents=True, exist_ok=True)
# SVG native pixel icons: integer geometry, transparent backgrounds, no font dependency.
shapes = {}
for name, color, rows in [
 ('cross','#91b9f3',['1100000011','1110000111','0111001110','0011111100','0001111000','0001111000','0011111100','0111001110','1110000111','1100000011']),
 ('circle','#f19b96',['0001111000','0111111110','0110000110','1100000011','1100000011','1100000011','1100000011','0110000110','0111111110','0001111000']),
 ('square','#e6a6ce',['1111111111','1111111111','1100000011','1100000011','1100000011','1100000011','1100000011','1100000011','1111111111','1111111111']),
 ('triangle','#88d5b0',['0000110000','0001111000','0001111000','0011001100','0011001100','0110000110','0110000110','1100000011','1111111111','1111111111'])]:
 shapes[name] = (color, {(6+x*2+dx,6+y*2+dy) for y,row in enumerate(rows) for x,c in enumerate(row) if c=='1' for dx in range(2) for dy in range(2)})
font = {'L':['100','100','100','100','111'], 'R':['110','101','110','101','101'], '1':['010','110','010','010','111'], '2':['110','001','010','100','111'], '3':['110','001','010','001','110']}
for name in ['L1','R1','L2','R2','L3','R3']:
 pixels = {(9+idx*8+x*2+dx,11+y*2+dy) for idx,ch in enumerate(name) for y,row in enumerate(font[ch]) for x,c in enumerate(row) if c=='1' for dx in range(2) for dy in range(2)}
 # Subtle bracket shape distinguishes shoulders/triggers/stick presses.
 pixels |= {(x,7) for x in range(7,25)} | {(x,24) for x in range(7,25)} | {(6,y) for y in range(8,24)} | {(25,y) for y in range(8,24)}
 shapes[name.lower()] = ('#eadfc3',pixels)
arrow = {(x,y) for y,row in enumerate(['00011000','00111100','01111110','11111111','00011000','00011000','00011000','00011000']) for x,c in enumerate(row) if c=='1'}
for idx,direction in enumerate(['up','right','down','left']):
 p = {(8+x*2+dx,8+y*2+dy) for x,y in arrow for dx in range(2) for dy in range(2)}
 for _ in range(idx): p = {(31-y,x) for x,y in p}
 shapes['dpad_'+direction] = ('#eadfc3',p)
 for side in ['l','r']:
  small = arrow.copy()
  for _ in range(idx): small = {(7-y,x) for x,y in small}
  p = {(8+x*2+dx,3+y*2+dy) for x,y in small for dx in range(2) for dy in range(2)}
  # Letter below direction; compact readable 3x5 glyph identifies which stick.
  p |= {(13+x*2+dx,21+y*2+dy) for y,row in enumerate(font[side.upper()]) for x,c in enumerate(row) if c=='1' for dx in range(2) for dy in range(2)}
  shapes[side+'stick_'+direction] = ('#eadfc3',p)
for name,(color,p) in shapes.items():
 outline = {(x+dx,y+dy) for x,y in p for dx,dy in [(-1,0),(1,0),(0,-1),(0,1)]} - p
 def rects(points): return ''.join(f'<rect x="{x}" y="{y}" width="1" height="1"/>' for x,y in sorted(points))
 svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" shape-rendering="crispEdges"><g fill="#0b121b">{rects(outline)}</g><g fill="{color}">{rects(p)}</g></svg>\n'
 (root/(name+'.svg')).write_text(svg,encoding='utf-8')
print('Created',len(shapes),'native SVG icons')
