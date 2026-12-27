# ghi áo, quần mới + hình nếp vào dong.glb, trọng số học được vào vai.json
from hoc import *
import pickle,sys
K=pickle.load(open('hoc.pkl','rb')); RA_,TB_=K['RA'],K['TB']; ra=sys.argv[1]
G=json.loads(json.dumps(j)); BUF=bytearray(B); 
def them(a,loai,ct,mm=False,target=None):
    while len(BUF)%4: BUF.append(0)
    b_=a.tobytes(); v={"buffer":0,"byteOffset":len(BUF),"byteLength":len(b_)}
    if target: v["target"]=target
    G['bufferViews'].append(v); BUF.extend(b_); x={"bufferView":len(G['bufferViews'])-1,"componentType":ct,"count":len(a),"type":loai}
    if mm: x["min"]=a.min(0).tolist(); x["max"]=a.max(0).tolist()
    G['accessors'].append(x); return len(G['accessors'])-1
def thua(d,ng):          # chỉ ghi những điểm có dịch, số 16 bit (±1)
    i=np.where(np.abs(d).max(1)>ng)[0].astype('<u4')
    if len(i)==0: i=np.array([0],'<u4')
    while len(BUF)%4: BUF.append(0)
    o=len(BUF); BUF.extend(i.tobytes()); G['bufferViews'].append({"buffer":0,"byteOffset":o,"byteLength":i.nbytes}); bi=len(G['bufferViews'])-1
    e=np.round(np.clip(d[i],-1,1)*32767).astype('<i2'); o=len(BUF); BUF.extend(e.tobytes()); G['bufferViews'].append({"buffer":0,"byteOffset":o,"byteLength":e.nbytes}); bv=len(G['bufferViews'])-1
    G['accessors'].append({"componentType":5122,"normalized":True,"count":len(d),"type":"VEC3","min":np.minimum(e.min(0),0).tolist(),"max":np.maximum(e.max(0),0).tolist(),"sparse":{"count":len(i),"indices":{"bufferView":bi,"componentType":5125},"values":{"bufferView":bv}}}); return len(G['accessors'])-1
ten_x={}
for ten,t,d in (('Ao','a',a),('Quan','q',q)):
    nen=d.P+TB_[t]; 
    for v,r in RA_.items():
        if r['t']==t: nen[r['ix']]+=r['m0']
    N0=phap(nen,d.F); ve=d.ve; at=d.d; cn=lambda x:np.concatenate([x,x[d.u].mean(1)])
    uv=d.uv; cv=cn(at['COLOR_0'].astype(float)) if 'COLOR_0' in at else None
    W=d.W4[:,SX][ve]; k4=np.argsort(-W,1)[:,:4]; w4=np.take_along_axis(W,k4,1); w4/=w4.sum(1,keepdims=True)
    x=next(n for n in G['nodes'] if n.get('name')==ten); m=G['meshes'][x['mesh']]; pr=m['primitives'][0]
    F=d.F2; ng=[]; tn=[]
    # hướng tam giác giữ như cũ
    pr['attributes']={"POSITION":them(nen[ve].astype('<f4'),'VEC3',5126,True,34962),"NORMAL":them(N0[ve].astype('<f4'),'VEC3',5126,False,34962),"TEXCOORD_0":them(uv.astype('<f4'),'VEC2',5126,False,34962),"TEXCOORD_1":them(np.zeros((len(ve),2),'<f4'),'VEC2',5126,False,34962),"JOINTS_0":them(k4.astype('<u2'),'VEC4',5123,False,34962),"WEIGHTS_0":them(w4.astype('<f4'),'VEC4',5126,False,34962)}
    if cv is not None: pr['attributes']["COLOR_0"]=them(cv.astype('<f4'),'VEC4' if cv.shape[1]==4 else 'VEC3',5126,False,34962)
    pr['indices']=them(F.astype('<u4').reshape(-1,1),'SCALAR',5125,False,34963)
    pr['targets']=[]
    for v,r in RA_.items():
        if r['t']!=t: continue
        for c in range(len(r['U'])):
            sd=r['C'][:,c].std(); u=np.zeros_like(nen); u[r['ix']]=r['U'][c]*sd; n1=phap(nen+u,d.F); n2=phap(nen-u,d.F); dn=(n1-n2)/2
            pr['targets'].append({"POSITION":thua(u[ve],1.5e-4),"NORMAL":thua(dn[ve],.008)}); tn.append('%s_%d'%(v,c)); r['B'][:,c]/=sd
    m['extras']={'targetNames':tn}; m['weights']=[0.]*len(tn); print(ten,len(ve),len(F),len(tn))
json.dump({v:dict(luoi={'a':'Ao','q':'Quan'}[r['t']],vung=[[k,w] for k,w in VUNG[v]],s=round(float(r['s']),4),c=np.round(r['c'],4).tolist(),B=np.round(r['B'],4).tolist()) for v,r in RA_.items()},open(ra+'/vai.json','w'),separators=(',',':'))
G.setdefault('extensionsUsed',[]); 'KHR_mesh_quantization' in G['extensionsUsed'] or G['extensionsUsed'].append('KHR_mesh_quantization')
# da nằm dưới vải: thu vào trong để không xuyên qua áo quần; càng xa mép vải thu càng nhiều
from scipy.spatial import cKDTree
x=next(n for n in G['nodes'] if n.get('name')=='Than'); pr=G['meshes'][x['mesh']]['primitives'][0]; T_=luoi('Than')[0][0]; TP=T_['POSITION'].astype(float); TN=T_['NORMAL'].astype(float); lun=np.zeros(len(TP))
for d in (a,q):
    n_=phap(d.P,d.F); k=cKDTree(d.P); dd_,i=k.query(TP); s_=np.sum((TP-d.P[i])*n_[i],1); bd=d.P[bien(d.F)]; xa=cKDTree(bd).query(d.P[i])[0]; trong=(s_<.004)&(dd_<.09); lun=np.maximum(lun,np.where(trong,np.clip((xa-.006)/.030,0,1),0))
print('da thu vao',(lun>.05).mean()); TP2=TP-TN*(lun*.014)[:,None]; pr['attributes']['POSITION']=them(TP2.astype('<f4'),'VEC3',5126,True,34962)
# bỏ dữ liệu không còn dùng
def don():
    dung=set()
    for m in G['meshes']:
        for p in m['primitives']:
            dung|=set(p['attributes'].values())|({p['indices']} if 'indices' in p else set())
            for g in p.get('targets',[]): dung|=set(g.values())
    for s in G.get('skins',[]): dung.add(s['inverseBindMatrices'])
    for an in G.get('animations',[]):
        for s in an['samplers']: dung|={s['input'],s['output']}
    ac=sorted(dung); ma={o:i for i,o in enumerate(ac)}; A_=[G['accessors'][i] for i in ac]; nb=bytearray(); bv=[]
    mv={}
    def view(i):
        if i in mv: return mv[i]
        v=dict(G['bufferViews'][i]); o=v.get('byteOffset',0)
        while len(nb)%4: nb.append(0)
        d_=BUF[o:o+v['byteLength']]; v['byteOffset']=len(nb); nb.extend(d_); bv.append(v); mv[i]=len(bv)-1; return mv[i]
    for x in A_:
        if 'bufferView' in x: x['bufferView']=view(x['bufferView'])
        if 'sparse' in x: x['sparse']['indices']['bufferView']=view(x['sparse']['indices']['bufferView']); x['sparse']['values']['bufferView']=view(x['sparse']['values']['bufferView'])
    for im in G.get('images',[]):
        if 'bufferView' in im: im['bufferView']=view(im['bufferView'])
    for m in G['meshes']:
        for p in m['primitives']:
            p['attributes']={k:ma[v] for k,v in p['attributes'].items()}
            if 'indices' in p: p['indices']=ma[p['indices']]
            for g in p.get('targets',[]): g.update({k:ma[v] for k,v in g.items()})
    for s in G.get('skins',[]): s['inverseBindMatrices']=ma[s['inverseBindMatrices']]
    for an in G.get('animations',[]):
        for s in an['samplers']: s['input']=ma[s['input']]; s['output']=ma[s['output']]
    G['accessors']=A_; G['bufferViews']=bv; return nb
nb=don()
while len(nb)%4: nb.append(0)
G['buffers'][0]['byteLength']=len(nb); s=json.dumps(G,separators=(',',':')).encode(); s+=b' '*(-len(s)%4)
open(ra+'/dong.glb','wb').write(struct.pack('<III',0x46546C67,2,28+len(s)+len(nb))+struct.pack('<II',len(s),0x4E4F534A)+s+struct.pack('<II',len(nb),0x004E4942)+bytes(nb)); print('MB',(len(nb)+len(s))/1e6)
