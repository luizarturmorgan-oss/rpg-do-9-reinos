pede("estado") anda(.3)
local function prox() for i=1,14 do local e=gui:FindFirstChild("Escolhas") if e then return e end for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Text=="" and b.Parent and b.Parent.ZIndex==12 and b.Parent.Visible then b.Activated:fire() break end end anda(.05) end return gui:FindFirstChild("Escolhas") end
local function op(n) local e=prox() if not e then diz("SEM ESCOLHA",n) return end local k=0 for _,b in e:GetChildren() do if b._c=="TextButton" then k=k+1 if k==n then diz("  >",b.Text) b.Activated:fire() anda(.4) return true end end end diz("SEM OPCAO",n) end
local function porta(nome) for _,q in desc(workspace,{}) do if q._c=="ProximityPrompt" and q.ObjectText==nome then vai(q.Parent.Position) anda(.3) q.Triggered:fire(LP) anda(.4) return true end end diz("SEM PORTA",nome) end
local function imortal() C().Humanoid.Health=C().Humanoid.MaxHealth end
local function limpa(t) local ini=agoraV while agoraV-ini<t do local m=acha() if not m or (m.PrimaryPart.Position-C().PrimaryPart.Position).Magnitude>120 then return end luta(m,10) anda(.4) end diz("NAO LIMPOU") end
local function fimT() diz("warn",table.concat(avisosW,"\n"):sub(1,500)) diz("ERROS",#erros) for i=1,math.min(6,#erros) do diz(erros[i]:sub(1,500)) end return table.concat(log,"\n") end
