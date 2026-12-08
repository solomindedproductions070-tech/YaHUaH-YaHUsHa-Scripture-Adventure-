"""Fetch selected CC0 Poly Haven assets at build time, never on a player's device."""
import hashlib, json, pathlib, shutil, tempfile, urllib.request, urllib.parse
ROOT = pathlib.Path(__file__).resolve().parent / 'v14_assets'
UA = 'YaHUsHaMindedProductions-ScriptureAdventure/14 (build pipeline)'
TEXTURES = {'ground':'forest_leaves_02','path':'forest_floor','bark':'bark_brown_01','rock':'mossy_rock'}
MODELS = {'tree':'island_tree_02','fern':'fern_02','rocks':'rock_moss_set_01'}
MAX_BYTES = 90 * 1024 * 1024

def fetch(url, limit=MAX_BYTES):
    if urllib.parse.urlparse(url).scheme != 'https': raise ValueError('HTTPS required')
    req=urllib.request.Request(url,headers={'User-Agent':UA})
    with urllib.request.urlopen(req,timeout=60) as r:
        data=r.read(limit+1)
    if len(data)>limit: raise ValueError('Asset exceeds download budget')
    return data

def file_bytes(meta):
    data=fetch(meta['url'])
    if meta.get('md5') and hashlib.md5(data).hexdigest().lower()!=str(meta['md5']).lower():
        raise ValueError('Checksum mismatch')
    if meta.get('size') and len(data)!=int(meta['size']): raise ValueError('Size mismatch')
    return data

def catalog(asset):
    return json.loads(fetch('https://api.polyhaven.com/files/'+asset,2*1024*1024))

def leaf(group, formats):
    for fmt in formats:
        candidate=group.get(fmt)
        if isinstance(candidate,dict) and 'url' in candidate: return candidate
    raise ValueError(f'No format in {list(group)}')

def texture(slot, asset, target):
    info=catalog(asset)
    for key in ('diff','nor_gl','rough'):
        api_key={'diff':'Diffuse','nor_gl':'nor_gl','rough':'Rough'}[key]
        group=info.get(api_key) or info.get(key)
        if not isinstance(group,dict) or '1k' not in group:
            raise ValueError(f'{asset}: missing {api_key}/1k; available: {list(info)}')
        meta=leaf(group['1k'],('png','jpg') if key=='nor_gl' else ('jpg','png'))
        data=file_bytes(meta)
        ext=pathlib.Path(urllib.parse.urlparse(meta['url']).path).suffix.lower()
        if ext not in ('.jpg','.png','.jpeg'): raise ValueError('Unexpected image format')
        # Godot loader finds either JPEG or PNG; preserve bytes and extension.
        (target/f'{slot}_{key}{ext}').write_bytes(data)

def model(slot, asset, target):
    info=catalog(asset)
    group=info['gltf']['1k']
    meta=leaf(group,('gltf','glb'))
    base=target/slot; base.mkdir()
    raw=file_bytes(meta)
    if raw[:4]==b'glTF':
        (base/'model.glb').write_bytes(raw); return
    doc=json.loads(raw)
    includes=meta.get('include',{}) or {}
    if not isinstance(includes,dict): raise ValueError('Unexpected dependency schema')
    downloaded={}
    for row in doc.get('buffers',[])+doc.get('images',[]):
        uri=row.get('uri','')
        if not uri or uri.startswith('data:'): continue
        if uri in downloaded:
            row['uri']=downloaded[uri]; continue
        clean=urllib.parse.unquote(uri).replace('\\','/')
        candidates=[(k,v) for k,v in includes.items() if urllib.parse.unquote(k).replace('\\','/')==clean or pathlib.PurePosixPath(k).name==pathlib.PurePosixPath(clean).name]
        if len(candidates)==1:
            data=file_bytes(candidates[0][1])
        else:
            # glTF relative URIs resolve relative to the published asset, never a local path.
            if clean.startswith('/') or ':' in clean or '..' in pathlib.PurePosixPath(clean).parts: raise ValueError('Unsafe glTF URI')
            data=fetch(urllib.parse.urljoin(meta['url'],uri))
        ext=pathlib.PurePosixPath(clean).suffix.lower()
        if ext not in ('.bin','.png','.jpg','.jpeg','.webp','.ktx2'): raise ValueError('Unknown dependency type: '+ext)
        name=f'dep_{len(list(base.iterdir())):03}{ext}'
        (base/name).write_bytes(data); downloaded[uri]=name; row['uri']=name
    (base/'model.gltf').write_text(json.dumps(doc,separators=(',',':')))

def main():
    with tempfile.TemporaryDirectory(dir=ROOT.parent) as tmp:
        dest=pathlib.Path(tmp)/'assets'; dest.mkdir()
        for slot,asset in TEXTURES.items():
            print('Material',asset,flush=True); texture(slot,asset,dest)
        for slot,asset in MODELS.items():
            print('Model',asset,flush=True); model(slot,asset,dest)
        (dest/'CREDITS.txt').write_text('Poly Haven – CC0 assets\nhttps://polyhaven.com/license\n'+'\n'.join('https://polyhaven.com/a/'+x for x in [*TEXTURES.values(),*MODELS.values()]))
        if ROOT.exists(): shutil.rmtree(ROOT)
        shutil.copytree(dest,ROOT)
    print('V14_ASSETS_OK',flush=True)
if __name__=='__main__':
    main()
    import v15_generate_humans
    v15_generate_humans.main()
