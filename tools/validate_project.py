"""Read-only resource/packaging audit: python tools/validate_project.py."""
from pathlib import Path
import json, re
ROOT=Path(__file__).resolve().parents[1]
def yy(path):
    text=path.read_text(encoding='utf-8-sig')
    # GameMaker serialization permits trailing commas.
    return json.loads(re.sub(r',\s*([}\]])',r'\1',text))
project=yy(ROOT/'The Ones We Reach.yyp')
errors=[]
folders={folder['folderPath'] for folder in project['Folders']}
folder_names={folder['folderPath']: folder['name'] for folder in project['Folders']}
seen_folders=set()
for folder in project['Folders']:
    rel=folder['folderPath']
    if rel in seen_folders: errors.append(f'Duplicate folder registration: {rel}')
    seen_folders.add(rel)
    if Path(rel).stem!=folder['name']:
        errors.append(f'Folder path/name mismatch: {rel} -> {folder["name"]}')
    path=ROOT/rel
    if not path.is_file():
        errors.append(f'Missing registered folder: {rel}')
        continue
    folder_data=yy(path)
    if folder_data.get('name')!=folder['name']:
        errors.append(f'Folder name mismatch: {rel}')
    parent=folder_data.get('folderPath','')
    if parent.startswith('folders/') and parent not in folders:
        errors.append(f'Unregistered parent folder: {rel} -> {parent}')
resources={r['id']['path'] for r in project['resources']}
for rel in resources:
    path=ROOT/rel
    if not path.is_file(): errors.append(f'Missing resource: {rel}');continue
    resource=yy(path)
    parent=resource.get('parent',{}).get('path','')
    if parent.startswith('folders/') and parent not in folders: errors.append(f'Unregistered folder: {rel} -> {parent}')
    if parent in folder_names and resource.get('parent',{}).get('name')!=folder_names[parent]:
        errors.append(f'Folder name mismatch: {rel} -> {parent}')
    for ref in re.findall(r'"path"\s*:\s*"([^"]+)"',path.read_text(encoding='utf-8-sig')):
        if ref.startswith(('folders/','texturegroups/')): continue
        if ref.endswith('.yy') and not (ROOT/ref).is_file(): errors.append(f'Missing reference: {rel} -> {ref}')
    if resource.get('resourceType')=='GMSprite':
        for frame in resource['frames']:
            image=path.parent/(frame['name']+'.png')
            if not image.is_file(): errors.append(f'Missing frame: {image}')
            for layer in resource['layers']:
                image=path.parent/'layers'/frame['name']/(layer['name']+'.png')
                if not image.is_file(): errors.append(f'Missing editable image: {image}')
included={str(Path(f['filePath'])/f['name']).replace('\\','/') for f in project['IncludedFiles']}
for rel in included:
    if not (ROOT/rel).is_file(): errors.append(f'Missing Included File: {rel}')
manifest=json.loads((ROOT/'datafiles/characters/manifest.json').read_text())
for config in manifest:
    for rel in ['datafiles/'+config,'datafiles/'+str(Path(config).parent/'dialogue.dialogue').replace('\\','/')]:
        if rel not in included: errors.append(f'Character file is not packaged: {rel}')
    data=json.loads((ROOT/'datafiles'/config).read_text())
    for name in [data['portrait']]+[name for mapping in data['world'].values() for name in mapping.values()]:
        if f'sprites/{name}/{name}.yy' not in resources: errors.append(f'Missing configured sprite: {name}')
if errors:
    print('\n'.join(errors));raise SystemExit(1)
print(f'PASS: {len(resources)} resources, folder registrations, all sprite frames/layers, {len(included)} Included Files, and character sprite bindings.')
