import sys, numpy as np, e2e
keys = ['eta','delta','s','enc/s','dec/s','Wv-pi/s',"D'-v /s","T'-T /s",'e_J/s','e_H/s','e_prod/s','e_J/defect','e_H/defect','min_eig_Delta','min_eig_Upsilon']
def fmt(v):
    if isinstance(v,(list,tuple)): return '['+','.join(f'{x:.3g}' for x in v)+']'
    return f'{v:.3g}'
which = sys.argv[2]
if which == 'rank':
    cases = [([('C',r)],1e-3,1e-3) for r in (3,4,5,6,7,9,12)] + [([('H',r)],1e-3,1e-3) for r in (3,4,5,6,8)]
elif which == 'rate':
    cases = [([('C',6)],a,a) for a in (1e-2,1e-3,1e-4,1e-5)] + [([('H',5)],a,a) for a in (1e-2,1e-3,1e-4,1e-5)]
elif which == 'sums':
    cases = [([('C',3),('H',3)],1e-3,1e-3), ([('C',4),('C',3),('H',3)],1e-3,1e-3), ([('H',4),('H',3)],1e-4,1e-4), ([('C',3)]*4,1e-3,1e-3)]
elif which == 'obst':
    cases = [([('C',r)],0.0,1.0/r**2) for r in (4,6,8,12,16)] + [([('H',r)],0.0,1.0/r**2) for r in (4,6,8)]
for blocks,a,h in cases:
    o = e2e.run(blocks,a,h,verbose=False)
    print(blocks,'a=',a,'h=',h,'n=',o['n'], flush=True)
    print('    '+'  '.join(f'{k}={fmt(o[k])}' for k in keys), flush=True)
