import bpy,re,numpy as np,json
D='/mnt/user-data/uploads/gialaptrano/_tam/nguoi/ra/BaTra/'
bpy.ops.wm.read_factory_settings(use_empty=True)
for f,o in (('MH_BaTra_Body.fbx','than'),('do.fbx','do')):
    a=set(bpy.data.objects); bpy.ops.import_scene.fbx(filepath=D+f); h=[x for x in bpy.data.objects if x not in a and x.type=='MESH']
    for x in h: print(f,x.name,len(x.data.vertices),len(x.data.polygons),[m.name for m in x.data.materials])
    x=[k for k in h if re.search(r'LOD0(\.\d+)?$',k.name)][0]; m=x.data; P=np.empty(len(m.vertices)*3); m.vertices.foreach_get('co',P); P=P.reshape(-1,3); M=np.array(x.matrix_world); P=P@M[:3,:3].T+M[:3,3]
    F=[]; mt=[]
    for p in m.polygons:
        v=list(p.vertices)
        for i in range(1,len(v)-1): F.append([v[0],v[i],v[i+1]]); mt.append(p.material_index)
    G=[g.name for g in x.vertex_groups]; W=np.zeros((len(P),len(G)),'f4')
    for i,v in enumerate(m.vertices):
        for g in v.groups: W[i,g.group]=g.weight
    np.savez_compressed('/home/claude/vai/%s.npz'%o,P=P,F=np.array(F),mt=np.array(mt),W=W,G=np.array(G),cha=json.dumps({re.sub(r'\.\d+$','',b.name):(re.sub(r'\.\d+$','',b.parent.name) if b.parent else '') for b in x.find_armature().data.bones})); print(P.min(0),P.max(0),G[:5],len(G))
