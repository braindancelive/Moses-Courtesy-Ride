-- Moses' Courtesy Ride 1.0.0 | VISE 0.9.10 | captured vehicle origin
local MODEL="0x10D323D555AC74DB"
local spot={x=-6451.88037109375,y=3264.3037109375,z=3.7699451446533203,a=0.8176665902137756}
local function log(s) vise.log("Moses' Courtesy Ride: "..s) end
local call=vise.native.call
local function yes(v) return v==true or v==1 end
local function no(v) return v==false or v==0 end
local function valid(h) return type(h)=="string" and #h==16 and vise.native.handle_valid(h) end
local function coords(h) return call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true) end
local function matches(h)
    if not valid(h) or not yes(call("ENTITY::DOES_ENTITY_EXIST","h->b",h)) then return false end
    return tostring(call("ENTITY::GET_ENTITY_MODEL","h->u64",h)):upper()==MODEL:upper()
end
local bike
local age,clock=0,0
local phase="idle"
local function release()
    pcall(call,"STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",MODEL)
end
local function closest(model,r)
    local h=call("VEHICLE::GET_CLOSEST_VEHICLE","v3,f32,u64,i32->h",spot.x,spot.y,spot.z,r,model,70)
    if h==nil then return nil end
    if type(h)~="string" or #h~=16 then error("vehicle query unavailable") end
    if valid(h) then return h end
end
local function distance(h)
    local x,y,z=coords(h)
    return math.sqrt((x-spot.x)^2+(y-spot.y)^2+(z-spot.z)^2),math.abs(z-spot.z)
end
local car,driver,lastD,passedRack,garageExit
local function reset()
    if phase=="loading" or phase=="pending" then release() end
    phase="idle"
    passedRack,garageExit=false,false
    lastD=nil
    car=nil
    driver=nil
    age=0
end
local function blocked()
    return (bike and matches(bike) and distance(bike)<15)
        or closest(MODEL,15) or closest("0x0000000000000000",2.5)
end
local function tick(dt)
    clock=clock+dt
    if clock<0.25 then return end
    age=age+clock
    clock=0
    if phase=="away" and age>300 then reset() end
    local mission
    if vise.story and vise.story.is_mission_active then mission=vise.story.is_mission_active()
    else mission=call("VISE::_IS_MISSION_ACTIVE","->b") end
    if not no(mission) then
        if phase=="loading" or phase=="pending" or age>300 then reset() end
        return
    end
    if not yes(call("PLAYER::IS_PLAYER_PLAYING","i32->b",0))
        or not no(call("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b")) then return end
    local ped=call("PLAYER::PLAYER_PED_ID","->h")
    if not valid(ped) then return end
    if driver and driver~=ped then log("Player handle changed") reset() return end
    local d,z=distance(ped)
    if d>55 or z>7 then
        if phase=="away" then return end
        if (phase=="driving" or (phase=="exit" and age<5))
            and lastD and lastD<=40 and (d-lastD>45 or z>7) then
            phase="away" age=0 log("Possible garage transition")
        else if phase~="idle" then log("Left shop radius "..phase) end reset() end
        return
    end
    lastD=d
    if phase=="pending" then
        local h=closest(MODEL,2.5)
        if matches(h) and distance(h)<=2.5 then
            bike=h
            reset()
            call("VEHICLE::SET_VEHICLE_HAS_BEEN_OWNED_BY_PLAYER","h,b->",h,true)
            call("VEHICLE::SET_VEHICLE_IS_STOLEN","h,b->",h,false)
            log("Replacement located")
        elseif age>10 then log("Spawn unconfirmed") reset() end
        return
    end
    local riding=call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",ped,false,false,false)
    if yes(riding) then
        local h=call("PED::GET_VEHICLE_PED_IS_USING","h,b->h",ped,false)
        if not valid(h) then return end
        if phase=="loading" then reset() end
        if h==car then passedRack=passedRack or d<10 phase="driving" age=0 return end
        reset()
        if d<=40 and call("VEHICLE::GET_PED_IN_VEHICLE_SEAT","h,i32->h",h,-1)==ped
            and yes(call("VEHICLE::IS_THIS_MODEL_A_CAR","u64->b",call("ENTITY::GET_ENTITY_MODEL","h->u64",h))) then
            passedRack=d<10 lastD=d car=h driver=ped phase="driving" log("Car observed near shop")
        end
        return
    end
    if not no(riding) or phase=="idle" then return end
    if phase=="away" then
        if d>40 then reset() return end
        phase="returned" age=0 log("Back on foot") return
    end
    if phase=="driving" then
        garageExit=passedRack and d>=19 and d<=31
        if garageExit then log("Garage approach matched, watching for walk back") end
        phase="exit" age=0 return
    end
    if phase=="exit" or phase=="returned" then
        if age>(garageExit and 90 or 25) then log("Exit timeout "..phase.." distance "..d) reset() return end
        if age<6 or d<3 or d>40 then return end
        if phase=="exit" and not no(call("ENTITY::DOES_ENTITY_EXIST","h->b",car)) then
            if not (garageExit and d<=12 and z<=3) then return end
            log("Walk back matched with car still present")
        end
        if blocked() then log("Original present or spot occupied") reset() return end
        log("Spot clear, requesting model")
        call("STREAMING::REQUEST_MODEL","u64->",MODEL)
        phase="loading" age=0 return
    end
    if phase=="loading" then
        if age>10 or d>40 or d<3 or blocked() then log("Loading cancelled age "..age.." distance "..d) reset() return end
        if not yes(call("STREAMING::HAS_MODEL_LOADED","u64->b",MODEL)) then return end
        local r=call("VISE::_CREATE_VEHICLE","u64,v3,f32->i32",MODEL,spot.x,spot.y,spot.z,spot.a)
        if r==1 then phase="pending" age=0 log("Replacement queued")
        elseif r~=0 then reset() log("Spawn refused") end
    end
end
local failed=false
vise.on_tick(function(dt)
    if failed then return end
    local ok,err=pcall(tick,dt or 0)
    if not ok then failed=true reset() log(tostring(err)) end
end)
vise.on_unload(reset)
log("1.0.0 ready")
