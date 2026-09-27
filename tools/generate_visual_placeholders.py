"""Export the replaceable prototype sprites. This is an offline authoring tool."""
from pathlib import Path
import copy, json, re, struct, uuid, zlib

ROOT = Path(__file__).resolve().parents[1]

def read(path):
    return json.loads(re.sub(r',\s*([}\]])', r'\1', path.read_text(encoding='utf-8-sig')))

def ident(value):
    return str(uuid.uuid5(uuid.NAMESPACE_URL, 'the-ones-we-reach/visual/'+value))

def make_png(path, pixels):
    h, w = len(pixels), len(pixels[0])
    raw = b''.join(b'\0' + bytes(v for px in row for v in px) for row in pixels)
    def chunk(tag, payload):
        return struct.pack('!I', len(payload))+tag+payload+struct.pack('!I', zlib.crc32(tag+payload)&0xffffffff)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR', struct.pack('!2I5B',w,h,8,6,0,0,0))
                     +chunk(b'IDAT',zlib.compress(raw,9))+chunk(b'IEND',b''))

class Canvas:
    def __init__(self,w,h):
        self.w,self.h=w,h
        self.p=[[(0,0,0,0) for _ in range(w)] for _ in range(h)]
    def rect(self,x,y,w,h,c):
        for yy in range(max(0,y),min(self.h,y+h)):
            for xx in range(max(0,x),min(self.w,x+w)): self.p[yy][xx]=c
    def line(self,x1,y1,x2,y2,c,width=2):
        steps=max(abs(x2-x1),abs(y2-y1),1)
        for i in range(steps+1):
            x=round(x1+(x2-x1)*i/steps);y=round(y1+(y2-y1)*i/steps)
            self.rect(x-width//2,y-width//2,width,width,c)

INK=(24,38,45,255); PANEL=(38,57,65,255); EDGE=(111,151,157,255)
TEAL=(73,151,160,255); CREAM=(228,219,190,255); GOLD=(243,203,112,255)

def sprite(name, frames, origin=4, folder='Sprites', speed=0):
    project=read(ROOT/'The Ones We Reach.yyp')
    template=read(ROOT/'sprites/spr_ui_face_placeholder/spr_ui_face_placeholder.yy')
    s=copy.deepcopy(template); s['name']=s['%Name']=name
    w,h=frames[0].w,frames[0].h
    s.update(width=w,height=h,bbox_left=0,bbox_top=0,bbox_right=w-1,bbox_bottom=h-1,origin=origin,nineSlice=None)
    s['parent']={'name':folder,'path':f'folders/{folder}.yy'}
    layer=ident(name+'/layer');s['layers'][0]['name']=s['layers'][0]['%Name']=layer
    seq=s['sequence'];seq['name']=seq['%Name']=name
    seq['xorigin']=w//2 if origin==4 else w//2
    seq['yorigin']=h//2 if origin==4 else h-6
    seq['length']=float(len(frames));seq['playbackSpeed']=float(speed or 30)
    track=seq['tracks'][0];key_template=copy.deepcopy(track['keyframes']['Keyframes'][0]);track['keyframes']['Keyframes']=[];s['frames']=[]
    rel=f'sprites/{name}/{name}.yy'
    for i,c in enumerate(frames):
        frame=ident(name+f'/frame/{i}')
        s['frames'].append({'$GMSpriteFrame':'v1','%Name':frame,'name':frame,'resourceType':'GMSpriteFrame','resourceVersion':'2.0'})
        key=copy.deepcopy(key_template);key['id']=ident(name+f'/key/{i}');key['Key']=float(i)
        key['Channels']['0']['Id']={'name':frame,'path':rel};track['keyframes']['Keyframes'].append(key)
        make_png(ROOT/f'sprites/{name}/{frame}.png',c.p)
        make_png(ROOT/f'sprites/{name}/layers/{frame}/{layer}.png',c.p)
    path=ROOT/rel;path.parent.mkdir(parents=True,exist_ok=True)
    path.write_text(json.dumps(s,indent=2)+'\n',encoding='utf-8')
    if not any(r['id']['path']==rel for r in project['resources']): project['resources'].append({'id':{'name':name,'path':rel}})
    (ROOT/'The Ones We Reach.yyp').write_text(json.dumps(project,indent=2)+'\n',encoding='utf-8')

def person(direction,step):
    c=Canvas(48,64);skin=(233,204,170,255);red=(174,76,70,255)
    c.rect(15,7,18,19,INK);c.rect(17,9,14,15,skin)
    c.rect(13,26,22,23,INK);c.rect(15,28,18,19,red)
    shift=[0,2,0,-2][step]
    c.rect(15,48,8,11+shift,INK);c.rect(26,48,8,11-shift,INK)
    c.rect(9,29+shift,5,15,skin);c.rect(34,29-shift,5,15,skin)
    if direction=='down': c.rect(20,17,2,2,INK);c.rect(27,17,2,2,INK)
    elif direction=='left': c.rect(17,17,3,2,INK);c.rect(13,18,4,3,skin)
    elif direction=='right': c.rect(28,17,3,2,INK);c.rect(31,18,4,3,skin)
    else: c.rect(17,9,14,12,INK)
    return c

for direction in ('down','up','left','right'):
    sprite(f'spr_player_{direction}_idle_placeholder',[person(direction,0)],origin=9,folder='Actors')
    sprite(f'spr_player_{direction}_walk_placeholder',[person(direction,i) for i in range(4)],origin=9,folder='Actors',speed=8)

c=Canvas(64,64)
c.rect(2,2,60,60,(243,203,112,70));c.rect(6,6,52,52,(0,0,0,0))
sprite('spr_interaction_highlight_placeholder',[c],folder='Actors')

faces=[]
for mood in range(3):
    c=Canvas(64,64);base=[(160,200,174,255),CREAM,(226,142,118,255)][mood]
    c.rect(7,7,50,50,INK);c.rect(10,10,44,44,base)
    c.rect(20,25,5,6,INK);c.rect(39,25,5,6,INK)
    if mood==0: c.line(22,39,32,45,INK,3);c.line(32,45,42,39,INK,3)
    elif mood==1: c.line(22,42,42,42,INK,3)
    else: c.line(22,46,32,39,INK,3);c.line(32,39,42,46,INK,3)
    faces.append(c)
sprite('spr_ui_face_moods_placeholder',faces)

def box(name,w,h,fill=PANEL,edge=EDGE):
    c=Canvas(w,h);c.rect(0,0,w,h,edge);c.rect(2,2,w-4,h-4,fill)
    sprite(name,[c])

box('spr_ui_stress_track_placeholder',64,16,INK)
box('spr_ui_slider_track_placeholder',64,12,INK)
box('spr_ui_slider_fill_placeholder',64,6,TEAL,TEAL)
box('spr_ui_slider_knob_placeholder',20,24,CREAM,INK)
box('spr_ui_world_missing_placeholder',48,64,(66,115,122,255))

c=Canvas(16,16);c.rect(0,0,16,16,(12,21,27,160))
sprite('spr_ui_dimmer_placeholder',[c])
for name,color in [('spr_ui_title_backdrop_placeholder',(22,32,38,255)),('spr_ui_ending_backdrop_placeholder',(26,31,35,255))]:
    c=Canvas(32,32);c.rect(0,0,32,32,color);sprite(name,[c])

c=Canvas(48,48);c.rect(6,16,36,26,INK);c.rect(8,18,32,22,TEAL)
c.rect(18,10,12,10,CREAM);c.rect(21,12,6,6,INK);c.rect(21,26,6,13,CREAM)
sprite('spr_item_field_kit_placeholder',[c])
print('Generated player animations and replaceable UI sprites.')
