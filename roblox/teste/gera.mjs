import {roda} from './roda.mjs';import fs from 'fs';
let r=await roda(`
local B,Mapa=require(pastaL.Boneco),require(pastaL.Mapa)
local ids,nid={},0 local function id(o) if not ids[o] then nid+=1 ids[o]="RBX"..nid end return ids[o] end
local X={} local function w(s) X[#X+1]=s end
local function n(v) local s=string.format("%.6g",v) return s=="-0" and "0" or s end
local function e(s) return (s:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;"):gsub('"',"&quot;")) end
local function v3(t,nm,v) w("<"..t..' name="'..nm..'"><X>'..n(v.X).."</X><Y>"..n(v.Y).."</Y><Z>"..n(v.Z).."</Z></"..t..">") end
local function prop(o,k,v) local t=typeof(v)
 local nm=({Size=o._i.anc.BasePart and "size" or o._c=="Fire" and "size_xml" or nil,Heat="heat_xml",Shape="shape",Health="Health_XML"})[k] or k
 if o._i.anc.GuiObject and k=="Size" then nm="Size" end
 if k=="AssemblyLinearVelocity" or k=="Parent" or k=="PrimaryPart" and not v then return end
 if k=="Color" and o._i.anc.BasePart then w('<Color3uint8 name="Color3uint8">'..tostring(255*16777216+math.floor(v.R*255+.5)*65536+math.floor(v.G*255+.5)*256+math.floor(v.B*255+.5)).."</Color3uint8>") return end
 if k=="Font" then w('<Font name="FontFace"><Family><url>rbxasset://fonts/families/'..v.Name..'.json</url></Family><Weight>400</Weight><Style>Normal</Style></Font>') return end
 if k=="Texture" then w('<Content name="Texture"><url>'..e(v)..'</url></Content>') return end
 if k=="Source" then w('<ProtectedString name="Source"><![CDATA['..v..']]></ProtectedString>') return end
 if t=="string" then w('<string name="'..nm..'">'..e(v).."</string>")
 elseif t=="boolean" then w('<bool name="'..nm..'">'..tostring(v).."</bool>")
 elseif t=="number" then local pt=({ZIndex="int",StarCount="int",Duration="int",StreamingMinRadius="int",StreamingTargetRadius="int"})[k] or "float" w("<"..pt..' name="'..nm..'">'..n(v).."</"..pt..">")
 elseif t=="Vector3" then v3("Vector3",nm,v)
 elseif t=="EnumItem" then w('<token name="'..nm..'">'..v.Value.."</token>")
 elseif t=="Color3" then w('<Color3 name="'..nm..'"><R>'..n(v.R).."</R><G>"..n(v.G).."</G><B>"..n(v.B).."</B></Color3>")
 elseif t=="CFrame" then w('<CoordinateFrame name="'..nm..'"><X>'..n(v[1]).."</X><Y>"..n(v[2]).."</Y><Z>"..n(v[3]).."</Z>") for i=0,2 do for j=0,2 do w("<R"..i..j..">"..n(v[4+i*3+j]).."</R"..i..j..">") end end w("</CoordinateFrame>")
 elseif t=="UDim2" then w('<UDim2 name="'..nm..'"><XS>'..n(v.X.Scale).."</XS><XO>"..v.X.Offset.."</XO><YS>"..n(v.Y.Scale).."</YS><YO>"..v.Y.Offset.."</YO></UDim2>")
 elseif t=="Instance" then w('<Ref name="'..nm..'">'..id(v).."</Ref>")
 else error("sem jeito de gravar "..k.." "..t) end end
local function grava(o) w('<Item class="'..o._c..'" referent="'..id(o)..'"><Properties>') local ks={} for k in o._v do ks[#ks+1]=k end table.sort(ks) for _,k in ks do prop(o,k,o._v[k]) end w("</Properties>") for _,c in o._ch do grava(c) end w("</Item>\\n") end
local function no(c,nome,pr) local o=novaI(c) o._v={Name=nome} for k,v in pr or {} do o._v[k]=v end return o end
local E=Enum
local ws=no("Workspace","Workspace",{StreamingEnabled=true,StreamingMinRadius=160,StreamingTargetRadius=640,Gravity=196.2})
local m=Mapa.construir(ws)
local ini=Mapa.lugar(1)*CFrame.new(Mapa.L[1].inicio)
local sp=novaI("SpawnLocation") sp.Name="Inicio" sp.Size=V3(12,1,12) sp.CFrame=CFrame.new(ini.X,0.2,ini.Z) sp.Anchored=true sp.Transparency=1 sp.CanCollide=false sp._v.Neutral=true sp._v.Duration=0 sp.Parent=ws
local rs=no("ReplicatedStorage","ReplicatedStorage") local lg=no("Folder","Legends") poePai(lg,rs)
local SRC=SRC_
for _,k in {"Dados","Continente","Boneco","Roupas","Armas","Criaturas","Mapa","Lugares","Relevo0","Relevo1","Relevo2","Relevo3","Relevo4","Relevo5","Relevo6","Relevo7","Relevo8","Relevo9","Relevo10","Relevo11","Animacao","Efeitos","Luz","Camera","Estilo","Janelas","Menu","Aventura","Mais","Cenas","Musica"} do poePai(no("ModuleScript",k,{Source=SRC[k]}),lg) end
local sss=no("ServerScriptService","ServerScriptService") poePai(no("Script","Servidor",{Source=SRC.Servidor}),sss)
local spl=no("StarterPlayer","StarterPlayer",{CameraMaxZoomDistance=42,CameraMinZoomDistance=6,LoadCharacterAppearance=false,EnableMouseLockOption=false})
local sps=no("StarterPlayerScripts","StarterPlayerScripts") poePai(sps,spl) poePai(no("LocalScript","Cliente",{Source=SRC.Cliente}),sps)
local scs=no("StarterCharacterScripts","StarterCharacterScripts") poePai(scs,spl)
poePai(no("LocalScript","Animate",{Source="-- vazio de propósito: a animação é a do próprio jogo (módulo Animacao)"}),scs)
poePai(no("Script","Health",{Source="-- vazio de propósito: a vida volta pelas regras de cada raça (script Servidor)"}),scs)
local c=B.novo({nome="StarterCharacter"}) local h=B.humanoide(c,"",100,16) h._v={Name="Humanoid",RigType=E.HumanoidRigType.R6,MaxHealth=100,Health=100,WalkSpeed=16,HealthDisplayType=E.HumanoidHealthDisplayType.AlwaysOff} poePai(c,spl)
local li=no("Lighting","Lighting",{Technology=E.Technology.Future,Brightness=1.9,ClockTime=9.5,GeographicLatitude=38,ShadowSoftness=.25,ExposureCompensation=-.2,GlobalShadows=true,Ambient=C3(.19,.19,.23),OutdoorAmbient=C3(.38,.39,.43),ColorShift_Top=C3(.1,.09,.07),EnvironmentDiffuseScale=.5,EnvironmentSpecularScale=.7})
poePai(no("Sky","Ceu",{StarCount=4200,SunAngularSize=13,MoonAngularSize=15,CelestialBodiesShown=true}),li)
poePai(no("Atmosphere","Atmosphere",{Density=.3,Offset=.15,Haze=1.4,Glare=.3,Color=C3(.82,.88,.95),Decay=C3(.5,.58,.74)}),li)
poePai(no("BloomEffect","Brilho",{Intensity=.28,Size=22,Threshold=2.2}),li)
poePai(no("SunRaysEffect","Raios",{Intensity=.09,Spread=.9}),li)
poePai(no("ColorCorrectionEffect","Cor",{Saturation=.13,Contrast=.1,Brightness=0,TintColor=C3(1,.99,.96)}),li)
poePai(no("DepthOfFieldEffect","Foco",{FarIntensity=.1,NearIntensity=0,FocusDistance=40,InFocusRadius=170}),li)
local te=no("Terrain","Terrain",{Decoration=true,GrassLength=.7,WaterColor=C3(.15,.5,.66),WaterTransparency=.62,WaterReflectance=.85,WaterWaveSize=.18,WaterWaveSpeed=12}) poePai(te,ws)
poePai(no("Clouds","Nuvens",{Cover=.56,Density=.62,Color=C3(1,1,1)}),te)
local pl=no("Players","Players",{RespawnTime=4})
w('<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">\\n')
local ht=no("HttpService","HttpService",{HttpEnabled=true})
for _,o in {ws,pl,li,rs,sss,spl,ht} do grava(o) end w("</roblox>\\n")
return table.concat(X)`.replace('SRC_','{'+['Dados','Continente','Boneco','Roupas','Armas','Criaturas','Mapa','Lugares','Relevo0','Relevo1','Relevo2','Relevo3','Relevo4','Relevo5','Relevo6','Relevo7','Relevo8','Relevo9','Relevo10','Relevo11','Animacao','Efeitos','Luz','Camera','Estilo','Janelas','Menu','Aventura','Mais','Cenas','Musica','Servidor','Cliente'].map(k=>k+'='+'[=====['+'\n'+fs.readFileSync('/home/user/rpg-do-9-reinos/roblox/src/'+k+'.lua','utf8')+']=====]').join(',')+'}'),{pecas:true});
if(!r.startsWith('<roblox'))console.log(r.slice(0,900));else{fs.writeFileSync('LegendsOfEternia.rbxlx',r);console.log(r.length)}process.exit(0)
