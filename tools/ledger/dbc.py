import struct
def load(path):
    b=open(path,'rb').read(); m,n,f,rs,ss=struct.unpack('<4sIIII',b[:20]); assert m==b'WDBC',path
    st=b[20+n*rs:20+n*rs+ss]
    rows=[struct.unpack_from('<%dI'%(rs//4),b,20+i*rs) for i in range(n)]
    return rows,st
def s(st,o):
    return st[o:st.index(b'\0',o)].decode('utf8','replace')
def i32(x): return x-(1<<32) if x>>31 else x
def f32(x): return struct.unpack('<f',struct.pack('<I',x))[0]
