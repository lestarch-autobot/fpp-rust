#!/usr/bin/env python3
"""Seeded generator of malformed multi-byte input under the stateful and multi-byte charsets of Java, around the buffer bounds of the reader. usage: charsets.py SEED N OUTDIR (N documents for each charset)"""
import random,sys,pathlib
seed,per,out=int(sys.argv[1]),int(sys.argv[2]),pathlib.Path(sys.argv[3])
r=random.Random(seed)
CS=['x-JISAutoDetect','ISO-2022-JP','ISO-2022-JP-2','x-windows-iso2022jp','x-windows-50221','x-windows-50220','ISO-2022-KR','ISO-2022-CN','x-ISO-2022-CN-GB','x-ISO-2022-CN-CNS','x-ISCII91','Shift_JIS','windows-31j','EUC-JP','x-eucJP-Open','GBK','GB18030','GB2312','Big5','Big5-HKSCS','EUC-KR','x-EUC-TW','x-windows-949','x-MS950-HKSCS','x-SJIS_0213','x-MS932_0213','x-Johab','x-PCK','x-windows-950','x-mswin-936','x-Big5-Solaris','x-euc-jp-linux','x-Big5-HKSCS-2001','x-MS950-HKSCS-XP','x-IBM943C','x-IBM949C','x-IBM950','x-IBM33722','x-IBM964','x-IBM970','x-IBM1383','x-IBM942C','x-IBM948','x-IBM1381','x-IBM29626C','x-COMPOUND_TEXT','CESU-8','UTF-8','x-UTF-16LE-BOM','JIS_X0201','x-JIS0208','JIS_X0212-1990']
ESC=[b'\x1b$B',b'\x1b(B',b'\x1b(J',b'\x1b$@',b'\x1b$)A',b'\x1b$)G',b'\x1b$*H',b'\x1b$)C',b'\x0e',b'\x0f',b'\x1bN',b'\x1bO',b'\x1b$(D',b'\x1b(I',b'\x1b$A',b'\x1b.A',b'\x1b',b'\x1b$',b'\x1b$)',b'\x8e',b'\x8f',b'\x8e\xa2',b'\xef',b'\xd9',b'\xe8',b'\xe9',b'\x81\x30',b'\x81\x30\x81']
def junk(n):
    out=b''
    while len(out)<n:
        k=r.random()
        if k<.25: out+=r.choice(ESC)
        elif k<.5: out+=bytes([r.randrange(0xa1,0xff),r.randrange(0xa1,0xff)])
        elif k<.65: out+=bytes([r.randrange(0x81,0xa0),r.randrange(0x40,0xfd)])
        elif k<.8: out+=bytes([r.randrange(0x21,0x7f)]).replace(b'-',b'x').replace(b'<',b'y').replace(b'&',b'z')
        else: out+=bytes([r.randrange(0x80,0x100)])
    return out[:n]
root=out; n=0
for cs in CS:
    for i in range(per):
        head=b'<?xml version="1.0" encoding="%s"?><enum name="E"><!--'%cs.encode()
        tgt=r.choice([8192,8192,16384,64,8192*3])+r.randrange(-6,7)
        mode=r.randrange(4)
        if mode==0:   # junk straddling the boundary
            pad=b' '*max(0,tgt-len(head)-r.randrange(0,6)); body=head+pad+junk(r.randrange(1,40))+b' --><item name="a" value="1"/></enum>'
        elif mode==1: # junk everywhere
            body=head+junk(tgt-len(head)+r.randrange(0,30))+b' --><item name="a" value="1"/></enum>'
        elif mode==2: # truncated at EOF
            pad=b' '*max(0,tgt-len(head)); body=head+pad+junk(r.randrange(1,12))
        else:         # junk inside attribute value
            body=b'<?xml version="1.0" encoding="%s"?><enum name="E"><item name="a" value="1" comment="'%cs.encode()+b'c'*r.randrange(0,max(1,tgt-90))+junk(r.randrange(1,60)).replace(b'"',b'q')+b'"/></enum>'
        d=root/('c%d_%s_%02d'%(seed,cs.replace('-','_'),i)); d.mkdir(parents=True,exist_ok=True)
        (d/'a.xml').write_bytes(body); (d/'args').write_text('a.xml\n'); n+=1
