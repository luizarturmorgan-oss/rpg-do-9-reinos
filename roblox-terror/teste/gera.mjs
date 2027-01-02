// monta o arquivo do Roblox Studio a partir de src/. depois: conf TurnoDaMeiaNoite.rbxlx TurnoDaMeiaNoite.rbxl
import {roda,fonte} from './roda.mjs';import fs from 'fs';
const SRC='{'+['Casa','Bonecos','Anim','Servidor','Cliente'].map(k=>k+'=[=====[\n'+fonte(k)+']=====]').join(',')+'}';
const r=await roda(`local ids,nid={},0 local function id(o) if not ids[o] then nid+=1 ids[o]="RBX"..nid end return ids[o] end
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
 if k=="CustomPhysicalProperties" then local a=v.a w('<PhysicalProperties name="CustomPhysicalProperties"><CustomPhysics>true</CustomPhysics><Density>'..n(a[1])..'</Density><Friction>'..n(a[2])..'</Friction><Elasticity>'..n(a[3])..'</Elasticity><FrictionWeight>1</FrictionWeight><ElasticityWeight>1</ElasticityWeight></PhysicalProperties>') return end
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

local ws=no("Workspace","Workspace",{StreamingEnabled=false,Gravity=196.2,FallenPartsDestroyHeight=-120})
require(pastaL.Casa).construir(ws)
local rs=no("ReplicatedStorage","ReplicatedStorage") local lg=no("Folder","Turno") poePai(lg,rs)
poePai(no("Folder","Estado"),lg) poePai(no("RemoteEvent","Acao"),lg) poePai(no("RemoteEvent","Efeito"),lg)
local SRC=SRC_
for _,k in {"Bonecos","Anim"} do poePai(no("ModuleScript",k,{Source=SRC[k]}),lg) end
local sss=no("ServerScriptService","ServerScriptService") poePai(no("Script","Servidor",{Source=SRC.Servidor}),sss)
local ss=no("ServerStorage","ServerStorage") poePai(no("ModuleScript","Casa (usado para montar a casa)",{Source=SRC.Casa}),ss)
local spl=no("StarterPlayer","StarterPlayer",{LoadCharacterAppearance=false,EnableMouseLockOption=false})
local sps=no("StarterPlayerScripts","StarterPlayerScripts") poePai(sps,spl) poePai(no("LocalScript","Cliente",{Source=SRC.Cliente}),sps)
local scs=no("StarterCharacterScripts","StarterCharacterScripts") poePai(scs,spl)
poePai(no("LocalScript","Animate",{Source="-- vazio de propósito: quem anima os bonecos é o módulo Anim"}),scs)
poePai(no("Script","Health",{Source="-- vazio de propósito: a vida aqui são os corações (script Servidor)"}),scs)
poePai(require(pastaL.Bonecos).baba(),spl)
local li=no("Lighting","Lighting",{Technology=E.Technology.Future,Brightness=1.1,ClockTime=0.5,GeographicLatitude=30,ShadowSoftness=.3,ExposureCompensation=.15,GlobalShadows=true,Ambient=C3(.13,.15,.27),OutdoorAmbient=C3(.2,.24,.42),EnvironmentDiffuseScale=.4,EnvironmentSpecularScale=.4})
poePai(no("Sky","Ceu",{StarCount=4000,MoonAngularSize=14,CelestialBodiesShown=true}),li)
poePai(no("Atmosphere","Atmosphere",{Density=.3,Offset=.1,Haze=1.5,Glare=0,Color=C3(.35,.4,.6),Decay=C3(.1,.12,.25)}),li)
poePai(no("BloomEffect","Brilho",{Intensity=.5,Size=24,Threshold=1.6}),li)
poePai(no("ColorCorrectionEffect","Cor",{Saturation=.12,Contrast=.12,Brightness=0,TintColor=C3(1,.98,.96)}),li)
local pl=no("Players","Players",{RespawnTime=4,CharacterAutoLoads=false})
w('<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">\\n')
for _,o in {ws,pl,li,rs,sss,ss,spl} do grava(o) end w("</roblox>\\n")
return table.concat(X)`.replace('SRC_',()=>SRC));
if(!r.startsWith('<roblox')){console.log(r.slice(0,900));process.exit(1)}
fs.writeFileSync('TurnoDaMeiaNoite.rbxlx',r);console.log('xml',r.length);process.exit(0)
