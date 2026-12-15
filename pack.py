from pathlib import Path
from xml.etree import ElementTree as E
p=Path(__file__).parent
root=E.Element('roblox',version='4')
for c in ['null','nil']: E.SubElement(root,'External').text=c
def item(parent,name,i):
 node=E.SubElement(parent,'Item',{'class':name,'referent':f'RBX{i:032X}'})
 return node,E.SubElement(node,'Properties')
for i,name in enumerate(['Workspace','Players','Lighting','ReplicatedStorage','StarterGui','StarterPlayer','SoundService'],1):
 node,props=item(root,name,i)
 E.SubElement(props,'string',name='Name').text=name
 if name=='StarterPlayer':
  scripts,props=item(node,'StarterPlayerScripts',8)
  E.SubElement(props,'string',name='Name').text='StarterPlayerScripts'
  ctl,props=item(scripts,'LocalScript',9)
  E.SubElement(props,'string',name='Name').text='Tavush Rally 84'
  E.SubElement(props,'ProtectedString',name='Source').text=(p/'Rally.client.luau').read_text()
E.indent(root)
(p/'Tavush-Rally-84.rbxlx').write_bytes(E.tostring(root,encoding='utf-8',xml_declaration=True))
assert E.parse(p/'Tavush-Rally-84.rbxlx').find('./Item[@class="StarterPlayer"]/Item[@class="StarterPlayerScripts"]/Item[@class="LocalScript"]/Properties/ProtectedString').text==(p/'Rally.client.luau').read_text()
print('Place XML valid; LocalScript source round-trip matches.')
