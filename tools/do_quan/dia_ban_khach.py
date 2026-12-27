# Đĩa trên bàn khách: thay cái đĩa dẹt bằng đĩa có chân, đáy phẳng, vành loe
import json,struct,numpy as np
NHAC=.0045
# mặt dưới từ tâm ra, vòng qua mép, mặt trên vào tâm
PR=[(0,.0045),(.064,.0045),(.0655,.0010),(.0670,.0),(.0700,.0),(.0715,.0012),(.0735,.0050),(.0850,.0068),(.0880,.0080),(.0985,.0168),(.1005,.0178),(.1015,.0190),(.1010,.0202),(.0990,.0203),(.0970,.0192),(.0870,.0105),(.0835,.0091),(.0800,.0088),(0,.0088)]
N=72
def dia():
    P=[];T=[];U=[];I=[]
    pr=np.array(PR); d=np.diff(pr,axis=0); d/=np.linalg.norm(d,axis=1)[:,None]
    n=np.c_[d[:,1],-d[:,0]]            # pháp tuyến ngoài của từng đoạn (r,y)
    nv=[]
    for i in range(len(pr)):
        a=n[max(i-1,0)]; b=n[min(i,len(n)-1)]; m=a+b; nv.append(m/np.linalg.norm(m))
    L=np.r_[0,np.cumsum(np.hypot(*np.diff(pr,axis=0).T))]
    for i,(r,y) in enumerate(pr):
        for k in range(N+1):
            t=2*np.pi*k/N; P.append((r*np.sin(t),y,r*np.cos(t))); T.append((nv[i][0]*np.sin(t),nv[i][1],nv[i][0]*np.cos(t))); U.append((r*np.sin(t),r*np.cos(t)))
    for i in range(len(pr)-1):
        for k in range(N):
            a=i*(N+1)+k; b=a+1; c=a+N+1; e=c+1
            for t in ((a,b,e),(a,e,c)):
                p=[np.array(P[x]) for x in t]; g=np.cross(p[1]-p[0],p[2]-p[0])
                if np.linalg.norm(g)<1e-12: continue
                m=sum(np.array(T[x]) for x in t); I+= t if g@m>0 else (t[0],t[2],t[1])
    return np.array(P,np.float32),np.array(T,np.float32),np.array(U,np.float32),np.array(I)
CT={5120:np.int8,5121:np.uint8,5122:np.int16,5123:np.uint16,5125:np.uint32,5126:np.float32}; NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
for ten,vl in (('qt_khay_1','nhom'),('qt_khay_2','ro_nhua')):
    b=open(f'/home/claude/khay/{ten}.glb','rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); bo=20+n+8
    def doc(i):
        a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; assert 'byteStride' not in v
        x=np.frombuffer(b,CT[a['componentType']],a['count']*NC[a['type']],bo+v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(a['count'],-1); return x.copy()
    B=bytearray(); A=[];V=[]
    def ghi(x,ty,mm=False,ix=False):
        while len(B)%4: B.append(0)
        V.append({'buffer':0,'byteOffset':len(B),'byteLength':x.nbytes,'target':34963 if ix else 34962}); B.extend(x.tobytes())
        a={'bufferView':len(V)-1,'componentType':{np.dtype(np.float32):5126,np.dtype(np.uint32):5125,np.dtype(np.uint16):5123,np.dtype(np.uint8):5121}[x.dtype],'count':len(x),'type':ty}
        if mm: a['min']=x.min(0).tolist(); a['max']=x.max(0).tolist()
        A.append(a); return len(A)-1
    P2,N2,U2,I2=dia()
    for m in j['meshes']:
        for p in m['primitives']:
            at={k:doc(i) for k,i in p['attributes'].items()}; ty={k:j['accessors'][i]['type'] for k,i in p['attributes'].items()}; I=doc(p['indices']).ravel().astype(np.int64)
            P=at['POSITION']; r=np.hypot(P[:,0],P[:,2])
            if j['materials'][p['material']]['name']==vl:
                la=np.zeros(len(P),bool)
                for q,ys in ((0,(.002,.004)),(.086,(0,)),(.088,(.0025,)),(.098,(.01,)),(.101,(.01,))):
                    for y in ys: la|=(abs(r-q)<3e-4)&(abs(P[:,1]-y)<3e-4)
                T=I.reshape(-1,3); bo_=la[T].all(1); print(ten,'bo',bo_.sum(),'tam giac dia tren',len(T),sorted(at))
                T=T[~bo_]; P[:,1]+=NHAC; k0=len(P); them={'POSITION':P2,'NORMAL':N2}
                for k in at:
                    if k.startswith('TEXCOORD'): them[k]=U2
                    elif k not in them: them[k]=np.repeat(np.median(at[k],axis=0)[None].astype(at[k].dtype),len(P2),0)
                at={k:np.r_[at[k],them[k].astype(at[k].dtype)] for k in at}; I=np.r_[T.ravel(),I2+k0]
            else: P[:,1]+=NHAC
            p['attributes']={k:ghi(at[k],ty[k],k=='POSITION') for k in at}; p['indices']=ghi(I.astype(np.uint32),'SCALAR',ix=True)
    if j.get('images'): raise SystemExit('co anh')
    j['accessors']=A;j['bufferViews']=V
    while len(B)%4: B.append(0)
    j['buffers']=[{'byteLength':len(B)}]; J=json.dumps(j,separators=(',',':')).encode(); J+=b' '*(-len(J)%4)
    open(f'/home/claude/g/models/do/{ten}.glb','wb').write(struct.pack('<III',0x46546C67,2,28+len(J)+len(B))+struct.pack('<II',len(J),0x4E4F534A)+J+struct.pack('<II',len(B),0x004E4942)+B)
