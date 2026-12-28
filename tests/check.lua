local xPos,loaded,occupied=-6440,true,false
local p,c,b,zero=("p"):rep(16),("c"):rep(16),("b"):rep(16),("\0"):rep(16)
local riding,exists,bike,run,spawn=false,true,false,nil,0
vise={on_tick=function(f)run=f end,on_unload=function()end,log=print,story={is_mission_active=function()return false end},native={handle_valid=function(h)return h~=zero end,call=function(n,s,h,...)
if n=="PLAYER::IS_PLAYER_PLAYING" or n=="VEHICLE::IS_THIS_MODEL_A_CAR" then return true end
if n=="ANIMSCENE::_IS_CUTSCENE_PLAYING" then return false end
if n=="PLAYER::PLAYER_PED_ID" or n=="VEHICLE::GET_PED_IN_VEHICLE_SEAT" then return p end
if n=="ENTITY::GET_ENTITY_COORDS" then return h==b and -6451.88 or xPos,3264.3,3.77 end
if n=="PED::IS_PED_IN_ANY_VEHICLE" then return riding end
if n=="PED::GET_VEHICLE_PED_IS_USING" then return c end
if n=="ENTITY::DOES_ENTITY_EXIST" then return (h==b and bike) or (h==c and exists) end
if n=="ENTITY::GET_ENTITY_MODEL" then return "0x10D323D555AC74DB" end
if n=="VEHICLE::GET_CLOSEST_VEHICLE" then local y,z,r,model=...
assert(r==15 or r==2.5)
if occupied and model=="0x0000000000000000" then return c end
return bike and b or zero end
if n=="STREAMING::HAS_MODEL_LOADED" then return loaded end
if n=="VISE::_CREATE_VEHICLE" then local x,y,z,a=...;assert(x==-6451.88037109375 and a==0.8176665902137756);spawn=spawn+1 bike=true return 1 end
end}}
dofile("scripts/moses_sanchez.luau")
local function steps(n)for i=1,n do run(.5)end end
steps(80) assert(spawn==0)
local function visit(sold)riding=true exists=true steps(4) riding=false exists=not sold steps(80) end
visit(false) assert(spawn==0)
bike=true visit(true) assert(spawn==0)
bike=false visit(true) assert(spawn==1)
visit(true) assert(spawn==1)

local function garage()
    riding=true exists=true steps(4)
    xPos=1000 riding=false steps(100)
    xPos=-6440 steps(14)
end
garage() assert(spawn==1)
bike=false occupied=true garage() occupied=false steps(100) assert(spawn==1)
loaded=false garage() bike=true loaded=true steps(20) assert(spawn==1)
bike=false garage() steps(50) assert(spawn==2)
bike=false steps(1000) assert(spawn==2)
riding=true steps(4)
for i=1,10 do xPos=xPos+6 steps(1) end
riding=false exists=false xPos=-6440 steps(80) assert(spawn==2)
print("passed")
local function delivery(near)
    exists=true riding=true
    for _,d in ipairs({25,15,near,15,24}) do xPos=-6451.88+d steps(2) end
    riding=false steps(58)
    xPos=-6451.88+8.138 steps(40)
end
delivery(14) assert(spawn==2)
bike=true delivery(6) assert(spawn==2)
bike=false delivery(6) assert(spawn==3)
bike=false steps(300) assert(spawn==3)
print("delivery passed")
