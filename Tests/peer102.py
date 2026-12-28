# Local interoperability fixture for the first packets of PowerToys v0.102.3290.
# Uses only per-run synthetic credentials, no user input or system clipboard.
import ctypes as ct, hashlib, os, socket, struct, subprocess, secrets
from pathlib import Path
base=Path(__file__).resolve().parent
crypt=ct.CDLL('/usr/lib/libSystem.B.dylib').CCCrypt
crypt.argtypes=[ct.c_uint32]*3+[ct.c_void_p,ct.c_size_t,ct.c_void_p,ct.c_void_p,ct.c_size_t,ct.c_void_p,ct.c_size_t,ct.POINTER(ct.c_size_t)]
def stream(secret,head,op):
    key=hashlib.pbkdf2_hmac('sha512',secret.encode(),head[:16],100000,32)
    iv=head[16:]
    def call(data):
        nonlocal iv
        out=ct.create_string_buffer(len(data)); n=ct.c_size_t()
        assert crypt(op,0,0,key,32,iv,data,len(data),out,len(data),ct.byref(n))==0
        assert n.value==len(data)
        iv=(data if op else out.raw)[-16:]
        return out.raw
    return call
def read(s,n):
    b=b''
    while len(b)<n:
        chunk=s.recv(n-len(b))
        if not chunk: raise EOFError(f"peer closed after {len(b)} of {n}")
        b+=chunk
    return b
def test(kind,wrong=False,host='localhost',mode='automatic'):
    secret=secrets.token_hex(8)
    h=secret.encode().ljust(32,b'\0')
    for _ in range(50001): h=hashlib.sha512(h).digest()
    magic=struct.pack('<H',(h[0]<<7)+h[1])
    def frame(t,i,body):
        b=bytearray(struct.pack('<IIII',t,i,83,255)+body+b'WINTEST'.ljust(32))
        if kind=='main':
            b[2:4]=magic
            b[1]=sum(b[2:32])%256
        return bytes(b)
    def parse(b,t):
        assert b[0]==t and b[32:64].strip()==b'LOCALTEST',(t,b[0])
        if kind=='main':
            assert b[2:4]==magic and b[1]==sum(b[2:32])%256
        else: assert b[1:4]==bytes(3)
        return b[16:32]
    def ack(b): return bytes(255-x for x in b)
    with socket.socket() as listener:
        listener.bind(('127.0.0.1',0));listener.listen(1);listener.settimeout(4)
        env=dict(os.environ,LOCAL_TEST_HOST=host,LOCAL_TEST_MODE=mode,LOCAL_TEST_PAIRING=secrets.token_hex(8) if wrong else secret)
        with subprocess.Popen([str(base/'check102'),kind,str(listener.getsockname()[1])],env=env,stdout=subprocess.PIPE,text=True) as client:
            conn,_=listener.accept()
            with conn:
                conn.settimeout(5)
                head=os.urandom(32)
                while head.startswith(b"MWB"): head=os.urandom(32)
                enc=stream(secret,head,0)
                challenge=os.urandom(16)
                first=b''.join(frame(126,i,challenge) for i in range(1,11)) if kind=='main' else frame(69,0,bytes(16))
                conn.sendall(head+enc(os.urandom(16)+first))
                remote=read(conn,32);assert remote!=head
                dec=stream(secret,remote,1)
                dec(read(conn,16))
                if wrong:
                    assert conn.recv(1)==b''
                elif kind=='main':
                    challenges=[parse(dec(read(conn,64)),126) for i in range(10)]
                    for i in range(10): assert parse(dec(read(conn,64)),127)==ack(challenge)
                    conn.sendall(enc(b''.join(frame(127,11+i,ack(v)) for i,v in enumerate(challenges))))
                    parse(dec(read(conn,64)),51)
                    # Synthetic packet roundtrip only. No UI hooks, no injection.
                    mouse=frame(123,31,struct.pack('<iiii',120,300,-120,0x200))[:32]
                    keyboard=frame(122,32,struct.pack('<qii',42,65,0x101))[:32]
                    conn.sendall(enc(mouse+keyboard))
                    assert dec(read(conn,64))==mouse+keyboard
                else:
                    parse(dec(read(conn,64)),79)
            out=client.communicate(timeout=4)[0].strip()
            assert client.returncode==0
            assert ('failure' if wrong else 'success' if kind=='main' else 'WINTEST') in out,out
            print('PASS',host,kind,mode,'wrong key rejected' if wrong else 'matching key',out)
test('main')
test('clipboard')
test('main',True)
test('main',host='127.0.0.1')
test('main',mode='legacy')
