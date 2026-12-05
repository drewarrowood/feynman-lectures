import sys, json
# usage: rep.py file pairs.json  (list of [old,new]); warns on missing
p=sys.argv[1]; s=open(p).read()
for a,b in json.load(open(sys.argv[2])):
    if a in s: s=s.replace(a,b)
    else: print('NOT FOUND:', a[:80])
open(p,'w').write(s)
