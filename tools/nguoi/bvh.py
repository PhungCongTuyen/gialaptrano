import numpy as np
def nap(f):
    L=open(f).read().split('\n'); N=[];st=[];i=0;ch=0
    while 'MOTION' not in L[i]:
        t=L[i].split()
        if t and t[0] in('ROOT','JOINT'): N.append(dict(n=t[1],p=st[-1] if st else -1)); st.append(len(N)-1)
        elif t and t[0]=='End': N.append(dict(n=N[st[-1]]['n']+'_end',p=st[-1],c=[],k=0)); st.append(len(N)-1)
        elif t and t[0]=='OFFSET': N[st[-1]]['o']=np.array([float(x) for x in t[1:]])
        elif t and t[0]=='CHANNELS': N[st[-1]]['c']=t[2:]; N[st[-1]]['k']=ch; ch+=int(t[1])
        elif t and t[0]=='}': st.pop()
        i+=1
    dt=float(L[i+2].split()[-1]); D=np.array([[float(x) for x in l.split()] for l in L[i+3:] if l.strip()])
    F=len(D); P={};R={}
    def rot(a,g):
        g=np.radians(g);c,s=np.cos(g),np.sin(g);M=np.zeros((F,3,3));o=np.ones(F);z=np.zeros(F)
        r={'X':[[o,z,z],[z,c,-s],[z,s,c]],'Y':[[c,z,s],[z,o,z],[-s,z,c]],'Z':[[c,-s,z],[s,c,z],[z,z,o]]}[a]
        for x in range(3):
            for y in range(3): M[:,x,y]=r[x][y]
        return M
    for q in N:
        M=np.tile(np.eye(3),(F,1,1)); T=np.tile(q['o'],(F,1))
        for a,c in enumerate(q['c']):
            v=D[:,q['k']+a]
            if 'position' in c: T=T.copy(); T[:,'XYZ'.index(c[0])]=v if q['p']<0 else T[:,'XYZ'.index(c[0])]+v
            else: M=M@rot(c[0],v)
        if q['p']<0: P[q['n']]=T;R[q['n']]=M
        else:
            a=N[q['p']]['n']; P[q['n']]=P[a]+np.einsum('fij,fj->fi',R[a],T); R[q['n']]=R[a]@M
    return P,R,dt
