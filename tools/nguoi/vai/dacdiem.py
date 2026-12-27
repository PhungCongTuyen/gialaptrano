from mo import *
def R_(q): x,y,z,w=np.moveaxis(q,-1,0); return np.stack([np.stack([1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],-1),np.stack([2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],-1),np.stack([2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)],-1)],-2)
def dd(Q):          # Q (m,n,4) -> đặc điểm từng dáng, chia nhóm
    R=lambda t:R_(Q[:,IX[t]]); h=lambda a,b,v:np.einsum('mji,mj->mi',R(a),np.einsum('mij,j->mi',R(b),np.array(v,float)))
    u=lambda a,b:(lambda v:v/np.linalg.norm(v))(J[IX[b]]-J[IX[a]]); f={}
    f['chau']=R('pelvis')[:,1,:]                      # hướng lên của thế giới trong hệ chậu
    f['lung3_y']=h('pelvis','spine_03',[0,1,0]); f['lung3_x']=h('pelvis','spine_03',[1,0,0]); f['lung5_y']=h('pelvis','spine_05',[0,1,0]); f['lung5_x']=h('pelvis','spine_05',[1,0,0]); f['nguc']=R('spine_05')[:,1,:]
    for b in 'lr':
        f['dui_'+b]=h('pelvis','thigh_'+b,u('thigh_'+b,'calf_'+b)); f['ong_'+b]=h('thigh_'+b,'calf_'+b,u('calf_'+b,'foot_'+b)); f['tay_'+b]=h('spine_05','upperarm_'+b,u('upperarm_'+b,'lowerarm_'+b)); f['cang_'+b]=h('upperarm_'+b,'lowerarm_'+b,u('lowerarm_'+b,'hand_'+b)); f['xoay_'+b]=h('spine_05','upperarm_'+b,[0,0,1])
    return f
VUNG={'ao':[('chau',1.),('lung3_y',1.2),('lung3_x',1.2),('lung5_y',.6),('lung5_x',.8),('dui_l',.9),('dui_r',.9),('tay_l',.7),('tay_r',.7)],
 'tay_l':[('tay_l',1.2),('xoay_l',.5),('nguc',.8),('cang_l',.25)],'tay_r':[('tay_r',1.2),('xoay_r',.5),('nguc',.8),('cang_r',.25)],
 'hong':[('chau',1.),('dui_l',1.),('dui_r',1.),('ong_l',.4),('ong_r',.4),('lung3_y',.4)],
 'chan_l':[('chau',.8),('dui_l',1.2),('ong_l',1.),('dui_r',.25)],'chan_r':[('chau',.8),('dui_r',1.2),('ong_r',1.),('dui_l',.25)]}
def ghep(f,v): return np.concatenate([f[k]*w for k,w in VUNG[v]],1)
VIEC=['tra0','tra4','ngot0','ngot6','tra2','sang','toi']
def tat_ca():
    A=[nap(v) for v in VIEC]; return [np.concatenate([a[i] for a in A]) for i in range(3)]
