#!/usr/bin/env python3
"""Seeded generator of semantic adversarial F Prime XML. usage: sem.py SEED N OUTDIR"""
import random,sys,pathlib
seed,n,out=int(sys.argv[1]),int(sys.argv[2]),pathlib.Path(sys.argv[3])
R=random.Random(seed)
TYPES=['U8','I8','U16','I16','U32','I32','U64','I64','F32','F64','bool','string','ENUM','NATIVE_INT_TYPE','NATIVE_UINT_TYPE','FwOpcodeType','A::B','A::B::C','::A','A::','','T','Fw::String','Serial','char','int','u8',' U32','U32 ','unsigned int','A.B','A:B','é','type','F32[3]','std::string']
NAMES=['a','A','x_1','_','type','port','module','state','1a','a b','a-b','','é','a::b','A.B','\u00a0','very_long_'+'x'*50,'&amp;','&lt;','&quot;q&quot;','constant','F32','true']
VALS=['0','1','-1','0x10','0X1F','010','1.5','-1.5e3','1e','.5','5.','+3','true','false','TRUE','&quot;s&quot;','&quot;','s','A::B','A::B::C','::','A::','::A','','  ','1 ','0b11','1_000','99999999999999999999999999','-0','NaN','inf','E.A','A B','&quot;a&quot;b&quot;','\\','a\\nb','&#10;','&#9;','&#13;','{','}','%','&amp;','é','\u2028','"',"'x'",'1,2','T()','-','0x','1u','1L','1.0f']
FMTS=['%d','%u','%ld','%lu','%lld','%llu','%s','%g','%c','%o','%lo','%llo','%x','%lx','%llx','%e','%f','%.3e','%.3f','%.3g','%.f','%5d','%-d','%%','%%d','%','{}','{','}','\\{','\\}','%d %s','%hd','%i','%X','%.10f','%.e','','a b','&quot;','\\n','\\','$1','$','%.0f%%','%p','é%d','%lld%llu%llx','%.3','%.3d','\\\\','\\&quot;','&#10;%d','%D','% d','%#x','%08x','%lf','%zu']
COMM=['c','','  c  ','a&#10;b','a&#10;&#10;b','&#10;','a&#13;&#10;b','@ x','@< y','\\','é','a\tb','&quot;','x'*200,' a &#10; b ','a&#10;','&#10;a','#','/*','@','a&#xD;b','\u0085','a\u2028b','&#x85;']
KINDS=['sync_input','async_input','guarded_input','output','input','sync','async','guarded','','Sync_Input','model']
INTS=['0','1','-1','0x10','','x','1.5','010','99999999999999999999999','+1',' 1','1 ','0X1f','0b1','1e3','٣','-0x10','0x','－1','1_0','00','08','0xG']
def pick(l): return R.choice(l)
def maybe(p): return R.random()<p
def attr(k,vals,p=0.9,q='"'):
    if not maybe(p): return ''
    v=pick(vals)
    if q=='"' and '"' in v: v=v.replace('"','&quot;')
    s=f' {k}={q}{v}{q}'
    if maybe(0.02): s+=s  # duplicate attribute
    return s
def attrs(*specs):
    l=[attr(*s) for s in specs]
    if maybe(0.15): R.shuffle(l)
    if maybe(0.08): l.append(attr(pick(['bogus','Name','NAME','xml:lang','xmlns','xmlns:a','a:name','comment','namespace','type','name','size','value','format','id','opcode','kind','data_type','priority','full','max_number','role','pass_by','array_size','default','len','severity','mnemonic','update','high_yellow','set_opcode','save_opcode','abbrev','base_id','base_id_window','num','port','component','level','modeler','queued','min_number','throttle','format_string','id_base','opcode_base','parameter_id_base','event_id_base','telemetry_id_base']),NAMES+VALS,1))
    return ''.join(l)
def kids(l):
    """mutate child list: drop, dup, shuffle, add junk"""
    l=[x for x in l if x]
    if maybe(0.12) and l: l.pop(R.randrange(len(l)))
    if maybe(0.12) and l: l.insert(R.randrange(len(l)+1),pick(l))
    if maybe(0.12): R.shuffle(l)
    if maybe(0.10): l.insert(R.randrange(len(l)+1),pick(['<bogus/>','text','<!-- c -->','<?pi x?>','<![CDATA[<x>]]>','<comment>late</comment>','<enum name="X"><item name="a"/></enum>','&amp;','<a:b xmlns:a="u"/>','<comment/>','<comment><b>x</b>y</comment>','<import_port_type>p</import_port_type>','<args/>','<return type="U32"/>','<members/>','<size>1</size>','<type>U8</type>','<format>%d</format>','<default/>','<item name="q" value="3"/>','<ports/>','<commands/>','<events/>','<telemetry/>','<parameters/>','<internal_interfaces/>','<ignore/>','<packet name="p" id="1" level="1"/>','<instance name="i" type="T" base_id="1"/>','<connection name="c"/>']))
    sep=pick(['','\n','\n  ',' '])
    return sep.join(l)
def comment(p=0.4): return f'<comment>{pick(COMM)}</comment>' if maybe(p) else ''
def enum(p=0.25):
    if not maybe(p): return ''
    items=[f'<item{attrs(("name",NAMES),("value",INTS,0.6),("comment",COMM,0.3))}/>' for _ in range(R.randrange(0,4))]
    return f'<enum{attrs(("name",NAMES))}>{kids(items)}</enum>'
def typed(tag,extra=(),body=True,name=True):
    sp=[("name",NAMES)] if name else []
    sp+=[("type",TYPES),("size",INTS,0.3),("comment",COMM,0.3)]+list(extra)
    inner=kids([enum(),comment(0.3)]) if body else ''
    return f'<{tag}{attrs(*sp)}>{inner}</{tag}>' if inner or maybe(0.5) else f'<{tag}{attrs(*sp)}/>'
def args(p=0.7):
    if not maybe(p): return ''
    return '<args>'+kids([typed('arg',[("pass_by",['value','reference','pointer','','Value'],0.3)]) for _ in range(R.randrange(0,4))])+'</args>'
def root(tag,specs,children):
    return f'<{tag}{attrs(*specs)}>{kids(children)}</{tag}>'
NS=("namespace",['N','A::B','A::B::C','','::','A::','::A','a b','module','A:B','A::::B','é',' N '],0.5)
def g_array():
    return root('array',[("name",NAMES),NS],[comment(),f'<type{attr("size",INTS,0.2)}>{pick(TYPES)}</type>',f'<size>{pick(INTS)}</size>',f'<format>{pick(FMTS)}</format>','<default>'+kids([f'<value>{pick(VALS)}</value>' for _ in range(R.randrange(0,4))])+'</default>',enum(0.05)])
def g_enum():
    return root('enum',[("name",NAMES),NS,("default",VALS,0.2),("serialize_type",TYPES,0.2)],[comment()]+[f'<item{attrs(("name",NAMES),("value",INTS),("comment",COMM,0.4))}/>' for _ in range(R.randrange(0,5))])
def g_struct():
    mem=[typed('member',[("format",FMTS,0.4),("array_size",INTS,0.2),("default",VALS,0.3)]) for _ in range(R.randrange(0,4))]
    return root('serializable',[("name",NAMES),NS,("typeid",INTS,0.1)],[comment(),f'<include_header>{pick(NAMES)}</include_header>' if maybe(0.2) else '','<import_serializable_type>x</import_serializable_type>' if maybe(0.2) else '','<members>'+kids(mem)+'</members>'])
def g_port():
    return root('interface',[("name",NAMES),NS],[comment(),args(),typed('return',[("pass_by",['value','reference'],0.2)],name=False) if maybe(0.4) else '', '<include_header>x</include_header>' if maybe(0.1) else ''])
def port_inst():
    return f'<port{attrs(("name",NAMES),("data_type",TYPES+["Fw::Cmd","Fw::CmdReg","Fw::CmdResponse","Fw::Log","Fw::LogText","Fw::Tlm","Fw::PrmGet","Fw::PrmSet","Fw::Time","Cmd","Fw::Cmd ","Serial","serial","Fw::Com"]),("kind",KINDS),("max_number",INTS,0.4),("min_number",INTS,0.1),("priority",INTS,0.3),("full",["assert","block","drop","hook","","Drop"],0.3),("role",["Cmd","CmdRegistration","CmdResponse","LogEvent","LogTextEvent","Telemetry","ParamGet","ParamSet","TimeGet","","bogus","ProductRecv"],0.3))}>{kids([comment(0.3)])}</port>'
def g_ports(): return root('ports',[],[port_inst() for _ in range(R.randrange(0,4))])
def cmd():
    return f'<command{attrs(("kind",KINDS),("opcode",INTS),("mnemonic",NAMES),("priority",INTS,0.3),("full",["assert","block","drop","","x"],0.3))}>{kids([comment(),args()])}</command>'
def g_commands(): return root('commands',[("opcode_base",INTS,0.2)],[cmd() for _ in range(R.randrange(0,4))])
def event():
    return f'<event{attrs(("id",INTS),("name",NAMES),("severity",["COMMAND","ACTIVITY_LO","ACTIVITY_HI","WARNING_LO","WARNING_HI","DIAGNOSTIC","FATAL","","fatal","X"]),("format_string",FMTS),("throttle",INTS,0.3))}>{kids([comment(),args()])}</event>'
def g_events(): return root('events',[("event_base",INTS,0.2)],[event() for _ in range(R.randrange(0,4))])
def chan():
    lim=[("low_red",VALS,0.15),("low_orange",VALS,0.15),("low_yellow",VALS,0.15),("high_yellow",VALS,0.15),("high_orange",VALS,0.15),("high_red",VALS,0.15)]
    return f'<channel{attrs(("id",INTS),("name",NAMES),("data_type",TYPES),("size",INTS,0.3),("abbrev",NAMES,0.2),("update",["always","on_change","","x"],0.4),("format_string",FMTS,0.5),*lim)}>{kids([comment(),enum()])}</channel>'
def g_tlm(): return root('telemetry',[("telemetry_base",INTS,0.2)],[chan() for _ in range(R.randrange(0,4))])
def param():
    return f'<parameter{attrs(("id",INTS),("name",NAMES),("data_type",TYPES),("size",INTS,0.3),("default",VALS,0.6),("set_opcode",INTS,0.8),("save_opcode",INTS,0.8))}>{kids([comment(),enum()])}</parameter>'
def g_params(): return root('parameters',[("parameter_base",INTS,0.2),("opcode_base",INTS,0.2)],[param() for _ in range(R.randrange(0,4))])
def iport():
    return f'<internal_interface{attrs(("name",NAMES),("priority",INTS,0.4),("full",["assert","block","drop","","x"],0.4))}>{kids([comment(),args()])}</internal_interface>'
def g_iports(): return root('internal_interfaces',[],[iport() for _ in range(R.randrange(0,4))])
def g_component():
    ch=[comment()]
    for _ in range(R.randrange(0,3)): ch.append(f'<{pick(["import_port_type","import_dictionary","import_serializable_type","import_enum_type","import_array_type","include_header","import_topology"])}>{pick(NAMES)}.xml</{"import_port_type"}>'.replace('</import_port_type>','</x>') if False else f'<import_port_type>{pick(NAMES)}</import_port_type>')
    for g in (g_ports,g_commands,g_events,g_tlm,g_params,g_iports):
        if maybe(0.5): ch.append(g())
    return root('component',[("name",NAMES),NS,("kind",["active","passive","queued","","Active","x"]),("modeler",["true","false","x"],0.2)],ch)
def inst(): return f'<instance{attrs(("name",NAMES+["a.b","a::b"]),NS,("type",NAMES),("base_id",INTS),("base_id_window",INTS,0.4),("kind",KINDS,0.2))}/>'
def endp(tag): return f'<{tag}{attrs(("component",NAMES+["a.b","a::b"]),("port",NAMES),("type",TYPES,0.7),("num",INTS))}/>'
def conn(): return f'<connection{attrs(("name",NAMES,0.7),("type",NAMES,0.1))}>{kids([endp("source"),endp("target")])}</connection>'
def g_top():
    return root(pick(['assembly','assembly','deployment']),[("name",NAMES),NS,("base_id",INTS,0.2),("base_id_window",INTS,0.2),("deployment",NAMES,0.1)],[comment(0.2)]+[f'<import_component_type>{pick(NAMES)}</import_component_type>' for _ in range(R.randrange(0,2))]+[inst() for _ in range(R.randrange(0,3))]+[conn() for _ in range(R.randrange(0,3))])
def pchan(): return f'<channel{attrs(("name",NAMES+["a.b","a.b.c",".a","a.",".","a..b","a::b.c"]))}/>'
def pkt(): return f'<packet{attrs(("name",NAMES),("id",INTS),("level",INTS))}>{kids([pchan() for _ in range(R.randrange(0,3))])}</packet>'
def g_packets():
    return root('packets',[("name",NAMES),NS,("size",INTS,0.5)],[f'<import_topology>{pick(NAMES)}</import_topology>' if maybe(0.3) else '']+[pkt() for _ in range(R.randrange(0,3))]+['<ignore>'+kids([pchan() for _ in range(R.randrange(0,3))])+'</ignore>'])
def g_other(): return root(pick(['struct','Array','ARRAY','x','port','topology','a:array','component.','','é']),[("name",NAMES)],[])
G=[g_array,g_enum,g_struct,g_port,g_ports,g_commands,g_events,g_tlm,g_params,g_iports,g_component,g_component,g_top,g_packets,g_other]
for i in range(n):
    d=out/f's{seed}_{i:05d}'; d.mkdir(parents=True)
    nfiles=1 if maybe(0.93) else R.randrange(2,4)
    names=[]
    for j in range(nfiles):
        g=pick(G); x=g()
        if maybe(0.3): x='<?xml version="1.0" encoding="UTF-8"?>\n'+x+'\n'
        fn=f'{g.__name__[2:]}{j}.xml'; names.append(fn)
        (d/fn).write_text(x,encoding='utf-8')
    (d/'args').write_text(' '.join(names)+'\n')
