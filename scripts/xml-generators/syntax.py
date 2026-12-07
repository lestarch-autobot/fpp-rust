#!/usr/bin/env python3
"""Seeded generator of XML-syntax adversarial inputs (bytes). usage: syntax.py SEED N OUTDIR"""
import random,sys,pathlib
seed,n,out=int(sys.argv[1]),int(sys.argv[2]),pathlib.Path(sys.argv[3])
R=random.Random(seed)
BASE=['<enum name="E" namespace="A::B"><comment>c</comment><item name="a" value="1" comment="x"/><item name="b" value="2"/></enum>',
'<serializable name="S"><members><member name="m" type="U32" format="%d" comment="q"/><member name="e" type="ENUM"><enum name="X"><item name="a"/></enum></member></members></serializable>',
'<array name="A"><type>string</type><size>2</size><format>%s</format><default><value>"a"</value><value>"b"</value></default></array>',
'<interface name="P"><comment>\n  multi\n  line\n</comment><args><arg name="a" type="U8" pass_by="reference"><comment>ac</comment></arg></args><return type="bool"/></interface>',
'<component name="C" kind="active" namespace="M">\n<ports><port name="p" data_type="Fw::Cmd" kind="input" max_number="2"/></ports>\n<events><event id="1" name="e" severity="FATAL" format_string="x %d"><args><arg name="a" type="U32"/></args></event></events>\n</component>',
'<assembly name="T"><instance name="i" namespace="N" type="C" base_id="0x100"/><connection name="c"><source component="i" port="o" type="P" num="0"/><target component="i" port="p" type="P" num="1"/></connection></assembly>',
'<packets name="P" namespace="N" size="100"><packet name="a" id="1" level="2"><channel name="i.c"/></packet><ignore><channel name="i.d"/></ignore></packets>']
FRAG=['<','>','&','&amp;','&lt;','&gt;','&apos;','&quot;','&#65;','&#x41;','&#0;','&#x0;','&#xD800;','&#xFFFE;','&#x10FFFF;','&#x110000;','&#1114112;','&#;','&#x;','&#xg;','&a;','&a','& ','&#65','&#x1F600;','&#9;','&#10;','&#13;','&#x85;','&#x2028;','&#1;','&#x7f;','&#x80;','&#x9f;',
'<!--','-->','<!-- -- -->','<!--->','<!---->','<!-- a --->','--','<![CDATA[',']]>','<![CDATA[x]]>','<![CDATA[]]]]><![CDATA[>]]>','<![cdata[x]]>','<![CDATA [x]]>',']]','<?','?>','<?pi?>','<?pi ?>','<?pi x?>','<?xml?>','<?XML x?>','<?xml-stylesheet href="a"?>','<?xmlx?>','<? pi?>','<?pi x ? > ?>','<?1?>','<?a:b?>',
'"',"'",'=',' ','\t','\n','\r','\r\n','\x00','\x01','\x08','\x0b','\x0c','\x1f','\x7f','\x85','\u2028','\ufffe','\uffff','\ud7ff','\ue000','\U0001F600','\U0010FFFF','é','\u0301','\ufeff','\u00a0',
'/','/>','</','</enum>','</x>','<x>','<x/>','<x','<x ','<x a','<x a=','<x a="','<x a="b"','<x a="b" a="c"/>','<x a=b/>','<x a = "b"/>',"<x a='b'/>",'<x a="<"/>','<x a="&lt;"/>','<x a="&#10;&#9; "/>','<x a="\n\t "/>','<x\na\n=\n"b"\n/>','<x a="1"b="2"/>','< x/>','<x / >','</x >','</ x>','<1/>','<-a/>','<a-b.c_d/>','<:/>','<:a/>','<a:/>','<a:b/>','<a:b:c/>','<a:b xmlns:a="u"/>','<x xmlns="u"/>','<x xmlns=""/>','<x xmlns:a=""/>','<x xmlns:xml="u"/>','<x xmlns:xmlns="u"/>','<x xml:space="preserve"/>','<x xml:lang="en"/>','<x a:b="c"/>','<x xmlns:a="u" a:b="1" xmlns:c="u" c:b="2"/>','<é/>','<x é="1"/>','<x \u00b7="1"/>','<\u00b7/>','<a\u0301/>','<\U00010000/>',
'<!DOCTYPE','<!DOCTYPE x>','<!ELEMENT x ANY>','<!ENTITY a "b">','<!ATTLIST x a CDATA "d">','<!NOTATION n SYSTEM "u">','<!','<!x>','<![','<![INCLUDE[','<![IGNORE[',']>','%a;','<!ENTITY','[',']']
PROLOG=['','<?xml version="1.0"?>','<?xml version="1.0" encoding="UTF-8"?>',"<?xml version='1.0' encoding='utf-8' standalone='yes'?>",'<?xml version="1.1"?>','<?xml version="1.1" encoding="UTF-8"?>','<?xml version="1.0" standalone="no"?>','<?xml version="1.0" standalone="maybe"?>','<?xml version="2.0"?>','<?xml version="1.2"?>','<?xml version="1"?>','<?xml version="1.0 "?>','<?xml encoding="UTF-8"?>','<?xml standalone="yes" version="1.0"?>','<?xml version="1.0" encoding="UTF-8" standalone="yes" x="y"?>','<?xml  version = "1.0"  ?>','<?xml version="1.0"encoding="UTF-8"?>','<?xml\tversion="1.0"\n?>','<?xml version="1.0"?','<?xml version="1.0">',' <?xml version="1.0"?>','\n<?xml version="1.0"?>','<?xml version="1.0"?><?xml version="1.0"?>','<?xml version=1.0?>','<?xml version="1.0\'?>','<?XML version="1.0"?>','<?xml version="1.0" encoding=""?>','<?xml version="1.0" encoding="1"?>','<?xml version="1.0" encoding="a b"?>','<?xml version="1.10"?>','<?xml version="1.1" standalone="yes"?>','<?xml version="1.0" Encoding="UTF-8"?>','<?xml version="" ?>','<?xml ?>','<?xml?>','<?xml version="1.0" encoding="UTF-8" ?>\r\n']
DTD=['','','','<!DOCTYPE enum>','<!DOCTYPE x>','<!DOCTYPE enum SYSTEM "x.dtd">','<!DOCTYPE enum PUBLIC "-//A//B" "x.dtd">','<!DOCTYPE enum PUBLIC "-//A//B">','<!DOCTYPE enum [<!ENTITY e "v">]>','<!DOCTYPE enum [<!ENTITY e "<item name=\'z\' value=\'9\'/>">]>','<!DOCTYPE enum [<!ENTITY e "&f;"><!ENTITY f "&e;">]>','<!DOCTYPE enum [<!ENTITY % p "<!ENTITY e \'v\'>">%p;]>','<!DOCTYPE enum [<!ENTITY e SYSTEM "ext.xml">]>','<!DOCTYPE enum [<!ENTITY e SYSTEM "file:///etc/hostname">]>','<!DOCTYPE enum [<!ENTITY e SYSTEM "missing.xml">]>','<!DOCTYPE enum [<!ATTLIST enum name CDATA "D" extra CDATA "dflt">]>','<!DOCTYPE enum [<!ATTLIST item value CDATA "77" comment NMTOKENS #IMPLIED>]>','<!DOCTYPE enum [<!ELEMENT enum (item*)>]>','<!DOCTYPE enum [<!ELEMENT enum EMPTY>]>','<!DOCTYPE enum [<!-- c --><?pi x?>]>','<!DOCTYPE enum [<!ENTITY e "v"><!ENTITY e "w">]>','<!DOCTYPE enum [<!ENTITY lt "x">]>','<!DOCTYPE enum [<!ENTITY amp "&#38;#38;">]>','<!DOCTYPE enum [<!NOTATION n SYSTEM "u"><!ENTITY e SYSTEM "u" NDATA n>]>','<!DOCTYPE enum [','<!DOCTYPE enum []','<!DOCTYPE>','<!DOCTYPE enum [<!ENTITY e "v">] >','<!DOCTYPE enum[<!ENTITY e \'&#60;\'>]>','<!DOCTYPE enum [<!ENTITY e "&#x26;lt;">]>','<!doctype enum>','<!DOCTYPE enum [<!ENTITY a "&b;&b;&b;&b;&b;&b;&b;&b;"><!ENTITY b "&c;&c;&c;&c;&c;&c;&c;&c;"><!ENTITY c "xxxxxxxxxx">]>','<!DOCTYPE enum [<!ENTITY e "a]]>b">]>','<!DOCTYPE enum [<!ENTITY e "<![CDATA[x]]>">]>','<!DOCTYPE enum [<!ENTITY e "<a>">]>','<!DOCTYPE enum [<![INCLUDE[<!ENTITY e "v">]]>]>','<!DOCTYPE enum [<!ATTLIST enum xmlns CDATA "u">]>','<!DOCTYPE enum [<!ATTLIST item name ID #REQUIRED>]>','<!DOCTYPE enum [<!ENTITY e "v" >\n%undefined;]>','<!DOCTYPE enum SYSTEM "missing.dtd" [<!ENTITY e "v">]>']
ENC=[None]*6+['utf-8-sig','utf-16','utf-16-le','utf-16-be','utf-32','utf-32-le','utf-32-be','latin-1','cp1252','ascii','cp037','shift_jis','euc_jp','gb18030','big5','iso2022_jp','utf-7','koi8-r','cp500','euc_kr']
DECL=['UTF-8','utf8','UTF8','UTF-16','utf-16','UTF-16LE','UTF-16BE','UTF-32','ISO-8859-1','latin1','US-ASCII','ASCII','windows-1252','Cp1252','Shift_JIS','EUC-JP','GB18030','Big5','ISO-2022-JP','IBM037','ebcdic-cp-us','UCS-2','ISO-10646-UCS-2','UCS-4','ISO-10646-UCS-4','UTF-7','x-nope','KOI8-R','UNICODE','UnicodeBig','utf-16le','UTF_8','ISO8859_1','646','CESU-8','x-UTF-16LE-BOM','X-UTF-32BE-BOM','UTF-32LE','ISO-2022-CN','x-JISAutoDetect','x-ISCII91','IBM500','EUC-KR','x-windows-949','ISO-2022-KR','x-MacRoman','hz','SCSU','BOCU-1']
def mut(s):
    k=R.randrange(1,4)
    for _ in range(k):
        op=R.randrange(6); i=R.randrange(len(s)+1)
        if op<3: s=s[:i]+R.choice(FRAG)+s[i:]
        elif op==3: j=min(len(s),i+R.randrange(1,6)); s=s[:i]+s[j:]
        elif op==4: s=s[:i]  if R.random()<0.5 else s[:i]+R.choice(FRAG)
        else:
            j=R.randrange(len(s)+1); a,b=min(i,j),max(i,j); s=s[:a]+s[a:b]*2+s[b:]
    return s
for i in range(n):
    d=out/f'y{seed}_{i:05d}'; d.mkdir(parents=True)
    body=R.choice(BASE) if R.random()<0.5 else BASE[0]
    r=R.random()
    if r<0.55: body=mut(body)
    if R.random()<0.25: body=body.replace('c</comment>','&e;</comment>').replace('value="2"','value="&e;"')
    pro=R.choice(PROLOG) if R.random()<0.5 else ''
    enc=R.choice(ENC)
    if enc and R.random()<0.7:
        dn=R.choice(DECL) if R.random()<0.6 else enc
        pro=f'<?xml version="{R.choice(["1.0","1.0","1.1"])}" encoding="{dn}"?>'
    dtd=R.choice(DTD) if R.random()<0.45 else ''
    sep=R.choice(['','\n','\n','\r\n',' ','<!-- c -->','<?pi?>'])
    tail=R.choice(['','','','\n','\n\n',' ','<!-- t -->','<?pi?>','x','<a/>','&amp;','\x00','\ufeff','<!DOCTYPE x>','<![CDATA[]]>','\r','</enum>'])
    doc=pro+sep+dtd+(sep if dtd else '')+body+tail
    try: b=doc.encode(enc or 'utf-8')
    except Exception: b=doc.encode(enc or 'utf-8',errors='replace')
    r=R.random()
    if r<0.08:  # raw byte damage
        for _ in range(R.randrange(1,3)):
            j=R.randrange(len(b)+1); b=b[:j]+bytes([R.choice([0x80,0xbf,0xc0,0xc1,0xc2,0xe0,0xed,0xa0,0xef,0xbb,0xbf,0xf0,0xf4,0x90,0xf5,0xfe,0xff,0x00,0x1b,0x0e,0x0f,0xfc,0xf8])])+b[j:]
    elif r<0.12: b=R.choice([b'\xef\xbb\xbf',b'\xff\xfe',b'\xfe\xff',b'\x00\x00\xfe\xff',b'\xff\xfe\x00\x00',b'\xef\xbb',b'\xef\xbb\xbf\xef\xbb\xbf',b'\x00',b'\xfe\xff\xfe\xff'])+b
    elif r<0.14: b=b[:R.randrange(len(b)+1)]
    (d/'a.xml').write_bytes(b)
    (d/'ext.xml').write_text('<item name="ext" value="5"/>')
    (d/'x.dtd').write_text('<!ENTITY e "fromdtd"><!ATTLIST enum namespace CDATA "D::T">')
    (d/'args').write_text('a.xml\n')
