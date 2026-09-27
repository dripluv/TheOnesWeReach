"""Generate small editable GameMaker sprite resources using only Python's standard library.
Run from any directory; only the eight named NPC placeholder sprites are regenerated.
"""
from pathlib import Path
import copy, json, re, struct, zlib, uuid
ROOT = Path(__file__).resolve().parents[1]
def load(path): return json.loads(re.sub(r',\s*([}\]])', r'\1', path.read_text(encoding='utf-8-sig')))
def save(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, indent=2)+'\n', encoding='utf-8')
def uid(name): return str(uuid.uuid5(uuid.NAMESPACE_URL, 'the-ones-we-reach/'+name))
def png(path, direction, frame):
    w,h=48,64
    pixels=[[(0,0,0,0) for x in range(w)] for y in range(h)]
    def rect(x,y,r,b,color):
        for yy in range(max(0,y),min(h,b)):
            for xx in range(max(0,x),min(w,r)): pixels[yy][xx]=color
    ink=(226,218,192,255); teal=(77,132,145,255); dark=(25,36,43,255)
    rect(15,8,33,27,dark);rect(17,10,31,25,ink)
    rect(13,26,35,49,dark);rect(15,28,33,47,teal)
    step=2 if frame==1 else -2 if frame==3 else 0
    rect(15,48,23,58+step,dark);rect(26,48,34,58-step,dark)
    rect(9,29+step,13,44+step,ink);rect(35,29-step,39,44-step,ink)
    if direction=='down': rect(19,17,21,20,dark);rect(27,17,29,20,dark)
    elif direction=='left': rect(17,17,20,20,dark);rect(13,19,17,22,ink)
    elif direction=='right': rect(28,17,31,20,dark);rect(31,19,35,22,ink)
    else: rect(17,10,31,21,dark)
    raw=b''.join(b'\0'+bytes(c for px in row for c in px) for row in pixels)
    def chunk(kind,data): return struct.pack('!I',len(data))+kind+data+struct.pack('!I',zlib.crc32(kind+data)&0xffffffff)
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('!2I5B',w,h,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(raw))+chunk(b'IEND',b''))

project=load(ROOT/'The Ones We Reach.yyp')
template=load(ROOT/'sprites/spr_ui_face_placeholder/spr_ui_face_placeholder.yy')
for direction in ['down','up','left','right']:
    for mode in ['idle','walk']:
        name=f'spr_npc_{direction}_{mode}_placeholder'; rel=f'sprites/{name}/{name}.yy'
        sprite=copy.deepcopy(template);sprite['name']=sprite['%Name']=name
        sprite.update(width=48,height=64,bbox_left=8,bbox_right=39,bbox_top=8,bbox_bottom=60,origin=9)
        sprite['parent']={'name':'Actors','path':'folders/Actors.yy'}
        layer=uid(name+'/layer');sprite['layers'][0]['name']=sprite['layers'][0]['%Name']=layer
        sprite['frames']=[]
        seq=sprite['sequence'];seq['name']=seq['%Name']=name;seq['xorigin']=24;seq['yorigin']=58
        count=1 if mode=='idle' else 4;seq['length']=float(count);seq['playbackSpeed']=8.0
        track=seq['tracks'][0];key_template=copy.deepcopy(track['keyframes']['Keyframes'][0]);track['keyframes']['Keyframes']=[]
        for i in range(count):
            frame=uid(name+f'/frame/{i}')
            sprite['frames'].append({'$GMSpriteFrame':'v1','%Name':frame,'name':frame,'resourceType':'GMSpriteFrame','resourceVersion':'2.0'})
            key=copy.deepcopy(key_template);key['id']=uid(name+f'/key/{i}');key['Key']=float(i);key['Channels']['0']['Id']={'name':frame,'path':rel};track['keyframes']['Keyframes'].append(key)
            png(ROOT/f'sprites/{name}/{frame}.png',direction,i)
            png(ROOT/f'sprites/{name}/layers/{frame}/{layer}.png',direction,i)
        save(ROOT/rel,sprite)
        if not any(r['id']['path']==rel for r in project['resources']): project['resources'].append({'id':{'name':name,'path':rel}})
save(ROOT/'The Ones We Reach.yyp',project)
print('Generated four idle sprites and four 4-frame walk animations (48 x 64).')
