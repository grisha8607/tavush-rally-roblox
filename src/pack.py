from pathlib import Path
from xml.etree import ElementTree as E
p=Path(__file__).parent
root=E.Element('roblox',version='4')
for c in ['null','nil']: E.SubElement(root,'External').text=c
num=0
def item(parent,cls,name=None,filename=None):
 global num
 num+=1
 node=E.SubElement(parent,'Item',{'class':cls,'referent':f'RBX{num:032X}'})
 props=E.SubElement(node,'Properties')
 E.SubElement(props,'string',name='Name').text=name or cls
 if filename: E.SubElement(props,'ProtectedString',name='Source').text=(p/filename).read_text()
 return node
module_files=[('Tracks','TavushTracks.luau'),('Race','Race.luau'),('TrafficContact','TrafficContact.luau'),('DakarGeometry','DakarGeometry.luau'),('ColorGeometry','ColorGeometry.luau'),('CinematicMesh','CinematicMesh.luau'),('CinematicWorld','CinematicWorld.luau'),('RaidGarage','RaidGarage.luau'),('LiveTrack','LiveTrack.luau'),('DriveRig','DriveRig.luau'),('Dunes','Dunes.luau'),('TireGeometry','TireGeometry.luau'),('SmoothView','SmoothView.luau'),('StudioGarage','StudioGarage.luau'),('SignatureShot','SignatureShot.luau'),('DuneGuide','DuneGuide.luau'),('ApexMotion','ApexMotion.luau'),('VergeFX','VergeFX.luau'),('DebedCamera','DebedCamera.luau'),('DebedContact','DebedContact.luau')]
module_files += [(f.stem,f.name) for f in sorted((*p.glob('DakarGeometry[0-9]*.luau'),*p.glob('ColorGeometry[0-9]*.luau'),*p.glob('TireGeometry[0-9]*.luau')))]
for name in ['Workspace','Players','Lighting','ReplicatedStorage','StarterGui','StarterPlayer','SoundService']:
 node=item(root,name)
 if name=='Lighting':
  props=node.find('Properties')
  E.SubElement(props,'token',name='LightingStyle').text='0'
  E.SubElement(props,'token',name='Technology').text='4'
  E.SubElement(props,'bool',name='PrioritizeLightingQuality').text='true'
  E.SubElement(props,'bool',name='GlobalShadows').text='true'
 if name=='StarterPlayer':
  scripts=item(node,'StarterPlayerScripts')
  ctrl=item(scripts,'LocalScript','Tavush Rally Raid','Rally.client.luau')
  for name,src in module_files: item(ctrl,'ModuleScript',name,src)
E.indent(root)
out=p/'Tavush-Rally-Apex-Debed-Fix.rbxlx'
out.write_bytes(E.tostring(root,encoding='utf-8',xml_declaration=True))
xml=E.parse(out)
for nm,src in [('Tavush Rally Raid','Rally.client.luau')]+module_files:
 assert any(el.findtext('string')==nm and el.findtext('ProtectedString')==(p/src).read_text() for el in xml.findall('.//Properties'))
print(out.name,out.stat().st_size)

