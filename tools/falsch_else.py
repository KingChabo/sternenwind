# finds "if A: ...; if B: ..." followed by elif/else at the same indentation: in GDScript that belongs to the INNER if
import re,glob
for p in sorted(glob.glob('scripts/*.gd')+glob.glob('tests/*.gd')):
    L=open(p).read().split('\n')
    for i in range(len(L)-1):
        a,b=L[i],L[i+1]; ta=len(a)-len(a.lstrip('\t')); tb=len(b)-len(b.lstrip('\t'))
        if ta==tb and re.match(r'\t*(elif|else)\b',b):
            k=re.sub(r'"[^"]*"','""',a); 
            if re.match(r'\t*(if|elif|else|for|while)\b',a) and re.search(r'[:;] (if|for|while) ',k): print(p,i+1,a.strip()[:170],'\n      ',b.strip()[:70])
# with "fix": put the body on its own line
import sys
if "fix" in sys.argv:
    for p in sorted(glob.glob('scripts/*.gd')+glob.glob('tests/*.gd')):
        L=open(p).read().split('\n'); O=[]
        for i,a in enumerate(L):
            b=L[i+1] if i+1<len(L) else ''; ta=len(a)-len(a.lstrip('\t')); tb=len(b)-len(b.lstrip('\t')); k=re.sub(r'"[^"]*"','""',a)
            if ta==tb and re.match(r'\t*(elif|else)\b',b) and re.match(r'\t*(if|elif|for|while)\b',a) and re.search(r'[:;] (if|for|while) ',k):
                d=0; s=False
                for j,c in enumerate(a):
                    if c=='"': s=not s
                    if s: continue
                    if c in '([{': d+=1
                    if c in ')]}': d-=1
                    if c==':' and d==0 and a[j+1:j+2]==' ': O+= [a[:j+1], '\t'*(ta+1)+a[j+2:]]; break
            else: O.append(a)
        open(p,'w').write('\n'.join(O))
