import json,struct,numpy as np
F='/home/claude/vai/dong_goc.glb'
b=open(F,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); B=b[28+n:]
def acc(i):
    a=j['accessors'][i]; t={5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'}[a['componentType']]; c={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]
    r=np.zeros((a['count'],c),t)
    if 'bufferView' in a:
        v=j['bufferViews'][a['bufferView']]; r=np.frombuffer(B,t,a['count']*c,v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,c).copy()
    if 'sparse' in a:
        s=a['sparse']; vi=j['bufferViews'][s['indices']['bufferView']]; vv=j['bufferViews'][s['values']['bufferView']]; it={5125:'<u4',5123:'<u2',5121:'u1'}[s['indices']['componentType']]
        r[np.frombuffer(B,it,s['count'],vi.get('byteOffset',0))]=np.frombuffer(B,t,s['count']*c,vv.get('byteOffset',0)).reshape(-1,c)
    if a.get('normalized') and a['componentType'] in (5121,5123): r=r.astype('f4')/{5121:255,5123:65535}[a['componentType']]
    return r
def luoi(ten):
    x=next(k for k in j['nodes'] if k.get('name')==ten); m=j['meshes'][x['mesh']]; r=[]
    for p in m['primitives']:
        d={k:acc(v) for k,v in p['attributes'].items()}; d['F']=acc(p['indices']).reshape(-1,3).astype(int); d['mat']=j['materials'][p['material']]['name'] if 'material' in p else None
        d['T']={t:acc(q['POSITION']) for t,q in zip(m.get('extras',{}).get('targetNames',[]),p.get('targets',[]))}; r.append(d)
    return r,j['skins'][x['skin']] if 'skin' in x else None
def xuong(sk):
    ib=acc(sk['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1); return [j['nodes'][k]['name'] for k in sk['joints']],ib
