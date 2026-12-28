"""Reads AzerothCore .conf.dist files."""
import re
def parse(p):
    L=open(p,encoding='utf-8').read().split('\n'); sec='General'; out=[]; docs={}; cur=None; i=0
    for n,l in enumerate(L):
        t=l.strip()
        m=re.match(r'^# ([A-Z][A-Z0-9 &/,()\'\-:]+)$',t)
        if m and n and L[n-1].startswith('####') : sec=m[1].strip()
        elif m and n and re.match(r'^#+$',L[n-1].strip()) and len(L[n-1].strip())>20: sec=m[1].strip()
        m=re.match(r'^#\s{2,6}([A-Za-z][\w.]+(?:\s*[,/]?\s*[A-Z][\w.]+)*)\s*$',l)
        if m and not l.startswith('#        '): 
            nm=m[1]; cur=nm; docs.setdefault(cur,[])
        elif t.startswith('#') and cur: docs[cur].append(t[1:].strip())
        elif not t: pass
        m=re.match(r'^([A-Za-z][\w.]*)\s*=\s*(.*)$',l)
        if m: out.append(dict(name=m[1],default=m[2].strip(),sec=sec,line=n,doc=None,cur=cur))
    for o in out:
        d=docs.get(o['name']) or docs.get(o['cur']) or []; o['doc']=re.sub(r'\s+',' ',' '.join(d)).strip()
    return out
