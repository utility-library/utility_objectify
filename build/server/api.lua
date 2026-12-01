if not leap then leap={}end;if not leap.deserialize then leap.deserialize=function(a,b)b=b or{}if b[a]then return b[a]end;local c=_type(a)if c~="table"or not a.__type then if c=="table"then if type(a.x)=="number"and type(a.y)=="number"then if type(a.z)=="number"then if type(a.w)=="number"then return vector4(a.x,a.y,a.z,a.w)else return vector3(a.x,a.y,a.z)end else return vector2(a.x,a.y)end else local d={}b[a]=d;for e,f in pairs(a)do d[e]=leap.deserialize(f,b)end;return d end else return a end end;local g=_G[a.__type]if not g then error("Class '"..a.__type.."' not found",2)end;g.__skipNextConstructor=true;local h=g()b[a]=h;if h.deserialize then h:deserialize(a)else for e,f in pairs(a)do if e~="__type"then h[e]=leap.deserialize(f,b)end end end;return h end end;if not leap.serialize then local i={}local j={}local k={__stack=true,__parent=true,super=true}local function l(m,n,o,h)local p={}for q=n,#m do local r=m[q]p[#p+1]=r.key.."<"..type(r.obj)..">"end;p[#p+1]=o.."<"..type(h)..">"return table.concat(p,".")end;local function s(h,o)local t=i[h]if t then error("leap.serialize: circular serialization loop detected: "..l(j,t,o,h),0)end;local u=#j+1;j[u]={obj=h,key=o}i[h]=u end;local function v(h)i[h]=nil;j[#j]=nil end;local function w(a)local x=a.__ignoreList;if not x then return k end;local y=table.clone(k)for e,f in pairs(x)do y[e]=f end;return y end;leap.serialize=function(a,b,o)b=b or{}o=o or"root"local c=_type(a)if c~="table"then return a end;local z=b[a]if z then return z end;s(a,o)local A,B=pcall(function()if a.serialize then local C={}b[a]=C;local D=a.serialize(a)if D==nil then b[a]=nil;return nil end;if type(D)~="table"then error("leap.serialize: custom serialize method must return a table",2)end;for e,f in pairs(D)do C[e]=leap.serialize(f,b,e)end;C.__type=a.__type;return C end;local d=_leap_internal_deepcopy(a,b,w(a),true)b[a]=d;return d end)v(a)if not A then error(B,2)end;return B end end;if not skipSerialize then skipSerialize=function(E,x)if _type(E)~="table"then error("skipSerialize: #1 passed argument must be a class, but got "..type(E),2)end;if not rawget(E.__prototype,"__ignoreList")then local F=E.__prototype.__ignoreList;E.__prototype.__ignoreList=F and table.clone(F)or{}end;if _type(x)=="table"then for e,f in pairs(x)do E.__prototype.__ignoreList[f]=true end elseif _type(x)=="string"then E.__prototype.__ignoreList[x]=true else error("skipSerialize: #2 passed argument must be a table or a string, but got "..type(x),2)end end end;if not _leap_internal_decodesig then local G={}_leap_internal_decodesig=function(H)local I=G[H]if I then return I end;local J,K,L=H:match("^(.*)|([^|]*)|([^|]*)$")local M={}for N in K:gmatch("[^,]+")do M[#M+1]={name=N}end;I={args=M,name=J}if L=="r"then I.has_return=true end;G[H]=I;return I end end;if not leap.fsignature then leap.fsignature=function(O)if _type(O)~="function"then error("leap.fsignature: passed argument must be a function, but got ".._type(O),2)end;if not __leap__introspection then return nil end;local P=__leap__introspection[O]if _type(P)=="string"then return _leap_internal_decodesig(P)end;return P end end;if not leap.registerfunc then leap.registerfunc=function(O,P)if not __leap__introspection then __leap__introspection=setmetatable({},{__mode="k"})end;__leap__introspection[O]=P;return O end end;if not leap.minimal then leap.minimal=false end;if not table.clone then table.clone=function(Q)local d={}for e,f in pairs(Q)do d[e]=f end;return d end end;if not _leap_internal_deepcopy then local _type=_type or type;local d=table.clone;_leap_internal_deepcopy=function(Q,R,S,T)if _type(Q)~="table"then return Q end;R=R or{}if R[Q]then return R[Q]end;local U=d(Q)R[Q]=U;for e,f in next,Q do if S and S[e]then U[e]=nil else local V=_type(f)if V=="table"then if f.__type~=nil and getmetatable(f)then U[e]=leap.serialize(f,R,e)else U[e]=_leap_internal_deepcopy(f,R,S,T)end elseif V=="function"and T then U[e]=nil end end end;return U end end;if not _leap_internal_copyfield then local _type=_type or type;local d=table.clone;_leap_internal_copyfield=function(Q)if _type(Q)~="table"then return Q end;local W=true;for X,f in next,Q do if _type(f)=="table"then return _leap_internal_deepcopy(Q)end;W=false end;if W then return{}end;return d(Q)end end;if not _type then _type=type;type=function(Y)local Z=_type(Y)if Z=="table"and Y.__type then return Y.__type else return Z end end end;if not _leap_internal_classBuilder then _leap_internal_classBuilder=function(a,b,c)b._leap_internal_decorators={}if not c then error("ExtendingNotDefined: "..a.." tried to extend a class that is not defined",2)end;if c.__prototype then b.__parent=c;setmetatable(b,{__index=c.__prototype})end;local d=b;local e={}while d do for f,g in next,d do if not e[f]then if _type(g)=="table"and f:sub(1,5)~="_leap"and f:sub(1,2)~="__"then e[f]=d end end end;if not d.__parent then break end;d=d.__parent.__prototype end;local h,i,j={},{},0;for f,k in next,e do j=j+1;h[j]=f;i[j]=k end;local l=_leap_internal_copyfield;local m=table.create;local n={__index=b,__tostring=function(self)if self.toString then return self:toString()else local o=""if not leap.minimal then for f,g in pairs(self)do if f~="super"and f:sub(1,5)~="_leap"and f:sub(1,2)~="__"then local p=_type(g)if p~="function"then local q=g;if p=="table"then if g.__type then q="<"..g.__type..":"..("%p"):format(g)..">"else q=tostring(g)end end;if p=="string"then q='"'..g..'"'end;o=o..f..": "..tostring(q)..", "end end end;o=o:sub(1,-3)end;return"<"..self.__type..":"..("%p"):format(self).."> "..o end end}local r={}for f,g in next,n do r[f]=g end;r.__gc=function(self)local s=self.destructor;if s then s(self)end end;_G[a]=setmetatable({__type=a,__prototype=b},{__index=function(self,f)local t=b[f]if type(t)=="function"then return function(u,...)if _type(u)=="table"and u.__type==self.__type then return t(nil,...)else return t(u,...)end end else return t end end,__newindex=function(self,f,g)if f:sub(1,2)=="__"then rawset(self,f,g)else error("attempt to assign class property '"..f.."' directly, please instantiate the class before assigning any properties",2)end end,__call=function(self,...)local v;if m and j>0 then v=m(0,j+1)v.__type=self.__type else v={__type=self.__type}end;for w=1,j do local x=h[w]v[x]=l(i[w][x])end;local y=b.destructor~=nil;setmetatable(v,y and r or n)local d=b;while d do if d._leap_internal_decorators then for z,A in pairs(d._leap_internal_decorators)do local B=v[A.name]local C=function(...)return B(v,...)end;leap.registerfunc(C,leap.fsignature(B))if not _G[A.decoratorName]then error("Decorator "..A.decoratorName.." does not exist",2)end;v[A.name]=_G[A.decoratorName](v,C,table.unpack(A.args))or B end end;if not d.__parent then break end;d=d.__parent.__prototype end;if not self.__skipNextConstructor then local D=v.constructor;if D then local E,F=pcall(D,v,...)if not E then error(F,2)end end end;if not y and rawget(v,"destructor")then setmetatable(v,r)end;self.__skipNextConstructor=nil;return v end})end;_leap_internal_classBuilder("Error",{constructor=function(self,G)self.message=G end,toString=function(self)return type(self)..": "..self.message end},{})end;if not _leap_internal_is_operator then _leap_internal_is_operator=function(v,H)if not v or not H then return false end;if _type(v)~="table"then return _type(v)==type(H)end;if _type(H)~="table"then error("leap.is_operator: #2 passed argument must be a class, but got ".._type(H),2)end;if v.__prototype then error("leap.is_operator: #1 passed argument must be a class instance, but got class",2)end;local I=v;while I and I.__type~=H.__type do if I.__parent or I.__prototype.__parent then I=I.__parent or I.__prototype.__parent else return false end end;return true end end; 
model = leap.registerfunc(function(_class, model, abstract)
    if type(model) == "table" then
        for k,v in pairs(model) do
            if IsClient then
                RegisterObjectScript(v, "main", _class)
            elseif IsServer then
                _class.__prototype[v] = leap.registerfunc(function(...)
                    _class.__prototype.model = v
                    _class.__prototype.abstract = abstract

                    local obj = _class(...)
                    obj.model = v
                    _class.__prototype.model = nil

                    return obj
                end, tostring(v).."||r")

                local normalized = v:gsub("UtilityNet:%w+:","")
                _class.__prototype[normalized] = _class.__prototype[v]
            end
        end

        _class.__models = model
    elseif type(model) == "string" then
        _class.__prototype.model = model

        if IsClient then
            RegisterObjectScript(model, "main", _class)
        elseif IsServer then
            _class.__prototype.abstract = abstract
        end
    end
end, "model|_class,model,abstract|")

plugin = leap.registerfunc(function(_class, plugin)
    if IsClient then
        Citizen.CreateThread(function()
            if _G[plugin].__prototype.OnPluginApply then
                _G[plugin].__prototype.OnPluginApply({}, _class.__prototype)
            end

            if _class.__models then
                for _,model in pairs(_class.__models) do
                    RegisterObjectScript(model, plugin, _G[plugin])
                end
            else
                local model = _class.__prototype.model
                RegisterObjectScript(model, plugin, _G[plugin])
            end
        end)
    elseif IsServer then
        if not _class.__prototype.__plugins then
            _class.__prototype.__plugins = {}
        end

        table.insert(_class.__prototype.__plugins, plugin)
    end
end, "plugin|_class,plugin|")

local  registerOneSyncEntity = leap.registerfunc(function(_class, _type, _model)
    if type(_model) == "table" then
        for k,v in pairs(_model) do
            _model[k] = "UtilityNet:".._type..":"..v
        end

        model(_class, _model, true)
    else
        model(_class, "UtilityNet:".._type..":".._model, true)
    end
end, "registerOneSyncEntity|_class,_type,_model|")

vehicle = leap.registerfunc(function(_class, _model)
    registerOneSyncEntity(_class, "Veh", _model)
end, "vehicle|_class,_model|")

ped = leap.registerfunc(function(_class, _model)
    registerOneSyncEntity(_class, "Ped", _model)
end, "ped|_class,_model|")

object = leap.registerfunc(function(_class, _model)
    registerOneSyncEntity(_class, "Obj", _model)
end, "object|_class,_model|")

state = leap.registerfunc(function(self, fn, key, value)
    if not self.__listenedStates then
        self.__listenedStates = {}
    end

    if not self.__listenedStates[key] then
        self.__listenedStates[key] = {}
    end

    table.insert(self.__listenedStates[key], {
        fn = fn,
        value = value
    })
end, "state|self,fn,key,value|")

event = leap.registerfunc(function(self, fn, key, ignoreRendering)
    RegisterNetEvent(key)
    AddEventHandler(key, function(...)
        if IsClient then
            if ignoreRendering then
                fn(...)
            else
                if AreObjectScriptsFullyLoaded(self.obj) then       
                    fn(...)
                end
            end
        elseif IsServer then
            fn(...)
        end
    end)
end, "event|self,fn,key,ignoreRendering|")



 
 
_leap_internal_classBuilder("EntitiesSingleton",{
    list = {},

    constructor = leap.registerfunc(function(self)
        self.list = {}
    end, "constructor||"),

    add = leap.registerfunc(function(self, entity)if _type(entity) ~= "table" and not _leap_internal_is_operator(entity, BaseEntity) then error('entity: must be (BaseEntity) or a derived class but got '..type(entity)..'', 2) end;
        self.list[entity.id] = entity
    end, "add|entity|"),

    createByName = leap.registerfunc(function(self, name)if type(name) ~= "string" then error('name: must be (string) but got '..type(name)..'', 2) end;
        return _G[name]()
    end, "createByName|name|r"),

    remove = leap.registerfunc(function(self, entity)if _type(entity) ~= "table" and not _leap_internal_is_operator(entity, BaseEntity) then error('entity: must be (BaseEntity) or a derived class but got '..type(entity)..'', 2) end;
        self.list[entity.id] = nil
    end, "remove|entity|"),

    get = leap.registerfunc(function(self, id)if type(id) ~= "number" then error('id: must be (number) but got '..type(id)..'', 2) end;
        return self.list[id]
    end, "get|id|r"),

    waitFor = leap.registerfunc(function(self, caller, id, timeout)if _type(caller) ~= "table" and not _leap_internal_is_operator(caller, BaseEntity) then error('caller: must be (BaseEntity) or a derived class but got '..type(caller)..'', 2) end;if type(id) ~= "number" then error('id: must be (number) but got '..type(id)..'', 2) end;if timeout == nil then timeout = 5000 end;if type(timeout) ~= "number" then error('timeout: must be (number) but got '..type(timeout)..'', 2) end;
        local start = GetGameTimer()

        while not self.list[id] and DoesEntityExist(caller.obj) do
            if GetGameTimer() - start > timeout then
                error(""..(type(caller))..": Entity "..(tostring(id)).." not found after "..(timeout).."ms, skipping", 2)
                return nil
            end

            Wait(0)
        end

        if not DoesEntityExist(caller.obj) then
            return
        end

        return self.list[id]
    end, "waitFor|caller,id,timeout|r"),

    getBy = leap.registerfunc(function(self, key, value)if type(key) ~= "string" then error('key: must be (string) but got '..type(key)..'', 2) end;
        for _, entity in pairs(self.list) do
            if type(value) == "function" then
                if value(entity[key]) then
                    return entity
                end
            else
                if entity[key] == value then
                    return entity
                end
            end
        end
    end, "getBy|key,value|r"),

    getAllBy = leap.registerfunc(function(self, key, value)if type(key) ~= "string" then error('key: must be (string) but got '..type(key)..'', 2) end;
        local ret = {}

        for k,v in pairs(self.list) do
            if type(value) == "function" then
                if value(v[key]) then
                    table.insert(ret, v)
                end
            else
                if v[key] == value then
                    table.insert(ret, v)
                end
            end
        end

        return ret
    end, "getAllBy|key,value|r")
}, {})

Entities = EntitiesSingleton()



 
local exposedEntitiesRpcs = {}        
local callbacks = {}
local namespace = (Config?.Namespace or GetCurrentResourceName()) .. ":"

SetRPCNamespace = leap.registerfunc(function(_namespace)
    namespace = _namespace
end, "SetRPCNamespace|_namespace|")

if not IsDuplicityVersion() then
    callbacks["GetCallbacks"] = true
end

local  rpc_hasreturn = leap.registerfunc(function(fn, _return)
    local sig = leap.fsignature(fn)
    return (function()if _return ~= nil then return  _return else return  sig.has_return end;end)()
end, "rpc_hasreturn|fn,_return|r")

local  rpc_function = leap.registerfunc(function(fn, _return)
    local sig = leap.fsignature(fn)
    _return = rpc_hasreturn(fn, _return)
    local tag = IsServer and "Server" or "Client"

    local name = namespace..""..(tag)..":"..sig.name

    if not _return then
        RegisterNetEvent(name)

        if IsServer then
            AddEventHandler(name, fn)
        else
            AddEventHandler(name, function(...)
                local first = ...
                if type(first) == "string" and first:sub(1, 2) == "cb" then
                    error(""..(sig.name)..": You cannot call a standard rpc as a callback, please dont use `await`")
                end
                
                fn(...)
            end)
        end
    else
        callbacks[sig.name] = true

        RegisterNetEvent(name)
        AddEventHandler(name, function(id, ...)
            if IsClient then
                if type(id) ~= "string" or id:sub(1, 2) ~= "cb" then
                    error(""..(sig.name)..": You cannot call a callback as a standard rpc, please use `await`")
                end
            end

            local source = source
            
                   
            local _cb = table.pack(fn(...))
            
            if _cb ~= nil then       
                if IsServer then
                    TriggerClientEvent(name, source, id, _cb)     
                else
                    TriggerServerEvent(name, id, _cb)     
                end
            end
        end)
    end
end, "rpc_function|fn,_return|")

local  checkRPCExposure = leap.registerfunc(function(ogname, source, classLabel, methodName)
    if not exposedEntitiesRpcs[classLabel] or not exposedEntitiesRpcs[classLabel][methodName] then
        error(""..(ogname).."("..(source).."): Class "..(classLabel).." doesn't expose "..(methodName).."")
        return false
    end

    return true
end, "checkRPCExposure|ogname,source,classLabel,methodName|r")

local  callRPC = leap.registerfunc(function(target, method, ...)
    return target[method](target, ...)
end, "callRPC|target,method|r")

local  rpc_entity = leap.registerfunc(function(className, fn, _return)
    local sig = leap.fsignature(fn)
    local ogname = sig.name
    sig.name = className.."."..sig.name
    
    
                        
                           
     
           
           
             
                 
           
       
    
                  
                       
                          
    
    local _fn = leap.registerfunc(leap.registerfunc(function(id, ...)
        local source = source or "SERVER"
        local entity = Entities:get(id)
        local tag = ""..(ogname).."("..(source)..")"

        if not entity and IsClient and ogname ~= "_askPermission" then
            local start = GetGameTimer()
            while not entity and GetGameTimer() - start < 5000 do
                Wait(0)
                entity = Entities:get(id)
            end
        end

        if not entity then
                           
            if ogname == "_askPermission" then
                return false
            end

            error(""..(tag)..": Entity with id "..(tostring(id)).." does not exist")
            return
        end

        local isPlugin = className:find("%.")
        if isPlugin then     
            local _className, pluginName = className:match("(.*)%.(.*)")

            if not entity.plugins or not entity.plugins[pluginName] then
                error(""..(tag)..": Entity with id "..(tostring(id)).." has no plugin "..(pluginName).."")
                return
            end

            if type(entity) ~= _className then
                error(""..(tag)..": Entity with id "..(tostring(id)).." is not a "..(className).."")
                return
            end

            local plugin = entity.plugins[pluginName]
            if not plugin[ogname] then
                error(""..(tag)..": Class "..(className).." doesnt define "..(ogname).."")
                return
            end

            if checkRPCExposure(ogname, source, className, ogname) then
                return callRPC(plugin, ogname, ...)
            end
        else
            if type(entity) ~= className then
                error(""..(tag)..": Entity with id "..(tostring(id)).." is not a "..(className).."")
                return
            end

            if not entity[ogname] then
                error(""..(tag)..": Class "..(className).." doesnt define "..(ogname).."")
                return
            end

            if checkRPCExposure(ogname, source, className, ogname) then
                return callRPC(entity, ogname, ...)
            end
        end
    end, tostring("leap.registerfunc").."|id|r"), sig)

    rpc_function(_fn, _return)

    if IsServer then
        if rpc_hasreturn(fn, _return) then
            TriggerClientEvent(namespace.."RegisterCallback", -1, sig.name)         
        end
    end

    sig.name = ogname
end, "rpc_entity|className,fn,_return|")

rpc = leap.registerfunc(function(fn, _return, c)
    if _type(fn) == "function" then
        rpc_function(fn, _return)
    else
        local class = fn
        local fn = _return
        local _return = c
        
        if not _leap_internal_is_operator(class,  BaseEntity) then
            error("The rpc decorator on classes is only allowed to be used on classes that inherit from BaseEntity")
        end

        local sig = leap.fsignature(fn)

        local className = nil

        if class.isPlugin then
            className = type(class.main) .. "." .. type(class)
        else
            className = type(class)
        end
        
        if not exposedEntitiesRpcs[className] then
            exposedEntitiesRpcs[className] = {}
        end

        if not exposedEntitiesRpcs[className][sig.name] then
            exposedEntitiesRpcs[className][sig.name] = true      

                    
            rpc_entity(className, fn, _return)
        end
    end
end, "rpc|fn,_return,c|")

srpc = leap.registerfunc(function(fn, _return, c)
    if IsServer then
        rpc(fn, _return, c)
    end
end, "srpc|fn,_return,c|")

crpc = leap.registerfunc(function(fn, _return, c)
    if IsClient then
        rpc(fn, _return, c)
    end
end, "crpc|fn,_return,c|")



 
if not UtilityNet then
    error("Please load the utility_lib before utility_objectify!")
end

local  findListeners = leap.registerfunc(function(id, cid)
    local listeners = exports["utility_lib"]:GetEntityListeners(id)
    if not listeners or #listeners == 0 then
        return nil
    end

    if cid ~= -1 then
        for _, listener in ipairs(listeners) do
            if tonumber(listener) == cid then
                return cid
            end
        end

        return nil
    end

    local targets = {}
    local added = {}
    for _, listener in ipairs(listeners) do
        local client = tonumber(listener)

        if not added[client] then
            added[client] = true
            targets[#targets + 1] = client
        end
    end

    return targets
end, "findListeners|id,cid|r")

local  waitForListeners = leap.registerfunc(function(id, cid, timeout)if timeout == nil then timeout = 5000 end;
    local start = GetGameTimer()

    while Entities:get(id) and GetGameTimer() - start < timeout do
        local targets = findListeners(id, cid)
        if targets then
            return targets
        end

        Citizen.Wait(50)
    end

    return findListeners(id, cid)
end, "waitForListeners|id,cid,timeout|r")

local client_rpc_mt, client_plugin_rpc_mt = nil  
client_rpc_mt = {
    __index = leap.registerfunc(function(self, key)
                  
        if key == "plugins" then
            local id = rawget(self, "id")
            local __type = rawget(self, "__type")
            local _await = rawget(self, "_await")

            local plugins = setmetatable({id = id, __type = __type, _await = _await}, client_plugin_rpc_mt)
            rawset(self, "plugins", plugins)  
            return plugins
        end

        if key == "await" then
            local id = rawget(self, "id")
            local __type = rawget(self, "__type")

            local await = setmetatable({id = id, __type = __type, _await = true}, client_rpc_mt)
            rawset(self, "await", await)  
            return await
        end


        local method = self.__type .. "." .. key
    
        local fn = leap.registerfunc(function(...)
            local n = select("#", ...)

            if n == 0 then        
                error(""..(method).." requires the client id as the first argument!", 2)
            end

            if n > 0 then
                local first, second = ...
                local selfCall = first and type(first) == self.__type and first.id == self.id
                
                local cid = selfCall and second or first
                if type(cid) ~= "number" then
                    error(""..(method).." requires the client id as the first argument!", 2)
                end

                local hasAwait = rawget(self, "_await")

                local call = leap.registerfunc(function(_cid, ...)
                                    
                    if hasAwait then
                                    
                        if selfCall then
                            return Client.await[method](_cid, self.id, select(3, ...))
                        else
                            return Client.await[method](_cid, self.id, select(2, ...))
                        end
                    else
                        if selfCall then
                            return Client[method](_cid, self.id, select(3, ...))
                        else
                            return Client[method](_cid, self.id, select(2, ...))
                        end
                    end
                end, "call|_cid|r")

                local targets = findListeners(self.id, cid)
                if targets then
                    return call(targets, ...)
                end

                if hasAwait then
                    targets = waitForListeners(self.id, cid)
                    if not targets then
                        return
                    end

                    return call(targets, ...)
                end

                local args = table.pack(...)
                Citizen.CreateThread(function()
                    local targets = waitForListeners(self.id, cid)
                    if targets then
                        call(targets, table.unpack(args, 1, args.n))
                    end
                end)
            end
        end, "fn||r")

        rawset(self, key, fn)  
        return fn
    end, "__index|self,key|r"),
    __newindex = leap.registerfunc(function(self, key, value)
        error("You can't register "..(IsServer and 'server' or 'client').." methods from the "..(IsServer and 'client' or 'server')..", please register them from the "..(IsServer and 'server' or 'client').." using the rpc decorator!")
    end, "__newindex|self,key,value|")
}

client_plugin_rpc_mt = {
    __index = leap.registerfunc(function(self, key)
                    
        local proxy = setmetatable({
            id = self.id,
            __type = type(self) .. "." .. key,
            plugins = self,
            _await = rawget(self, "_await")
        }, client_rpc_mt)

        rawset(self, key, proxy)  
        return proxy
    end, "__index|self,key|r"),
    __newindex = leap.registerfunc(function(self, key, value)
        error("You can't register "..(IsServer and 'server' or 'client').." methods from the "..(IsServer and 'client' or 'server')..", please register them from the "..(IsServer and 'server' or 'client').." using the rpc decorator!")
    end, "__newindex|self,key,value|")
}

                 
local EMPTY_PLUGINS = {}
local EMPTY_CHILDREN = {}

 _leap_internal_classBuilder("BaseEntity",
  {
    id = nil,
    state = nil,
    main = nil,
    parent = nil,

    constructor = leap.registerfunc(function(self, coords, rotation, options)if type(coords) ~= "vector3" and type(coords) ~= "nil" then error('coords: must be (vector3 | nil) but got '..type(coords)..'', 2) end;if type(rotation) ~= "vector3" and type(rotation) ~= "nil" then error('rotation: must be (vector3 | nil) but got '..type(rotation)..'', 2) end;if options == nil then options = {} end;
        if self.isPlugin then
            return
        end

        self.children = EMPTY_CHILDREN
        self.plugins = EMPTY_PLUGINS

        if self.__plugins then
            self.plugins = {}

            for k,v in pairs(self.__plugins) do
                local _plugin = _G[v]

                            
                _plugin.__skipNextConstructor = true
                
                                  
                _plugin.__prototype.isPlugin = true
                _plugin.__prototype.main = self

                local instance = _plugin(nil)

                      
                _plugin.__prototype.isPlugin = nil
                _plugin.__prototype.main = nil

                       
                instance.isPlugin = true
                instance.main = self
                
                self.plugins[v] = instance
            end
        end

        if coords ~= nil then
            self:create(coords, rotation, options)
        end
    end, "constructor|coords,rotation,options|"),

    deconstructor = leap.registerfunc(function(self)
        self:destroy()
    end, "deconstructor||"),
    
    destroy = leap.registerfunc(function(self)
        Entities:remove(self)

        self:callOnAll("OnDestroy")

        if self.id and UtilityNet.DoesUNetIdExist(self.id) then
            UtilityNet.DeleteEntity(self.id)
        end

        if self.__stateChangeHandler then
            UtilityNet.RemoveStateBagChangeHandler(self.__stateChangeHandler)
        end

        if self.parent then
            self.parent:removeChild(self)
        end
    end, "destroy||"),

    init = leap.registerfunc(function(self, id, state, client)
        self.id = id
        self.state = state

        if self.isPlugin then
            self.client = setmetatable({id = self.id, __type = self.main.__type.."."..self.__type}, client_rpc_mt)
            local plugins = setmetatable({id = self.id, __type = self.main.__type}, client_plugin_rpc_mt)
            rawset(self.client, "plugins", plugins)  
        else
            self.client = client
        end

        if self.__listenedStates and next(self.__listenedStates) then
            local  onStateChange = leap.registerfunc(function(listeners, value, initial)
                for _, data in pairs(listeners) do
                    if data.value ~= nil then
                        if value ~= data.value then
                            goto continue_1
                        end
                    end

                    data.fn(value, initial) ::continue_1::
                end
            end, "onStateChange|listeners,value,initial|")

            for key, listeners in pairs(self.__listenedStates) do
                Citizen.CreateThread(function()
                    onStateChange(listeners, self.state[key], true)
                end)
            end

            self.__stateChangeHandler = UtilityNet.AddStateBagChangeHandler(self.id, leap.registerfunc(function(key, value)
                local listeners = self.__listenedStates[key]

                if listeners then
                    onStateChange(listeners, value, false)
                end
            end, tostring("UtilityNet.AddStateBagChangeHandler").."|key,value|"))
        end

        if self.plugins then
            for k,v in pairs(self.plugins) do
                v:init(id, state)
            end
        end
    end, "init|id,state,client|"),

    callOnAll = leap.registerfunc(function(self, method, ...)
        if self[method] then
            self[method](self, ...)
        end

        if self.plugins then
            for k,v in pairs(self.plugins) do
                if v[method] then
                    v[method](v, ...)
                end
            end
        end
    end, "callOnAll|method|"),

    create = leap.registerfunc(function(self, coords, rotation, options)if type(coords) ~= "vector3" then error('coords: must be (vector3) but got '..type(coords)..'', 2) end;if type(rotation) ~= "vector3" and type(rotation) ~= "nil" then error('rotation: must be (vector3 | nil) but got '..type(rotation)..'', 2) end;if options == nil then options = {} end;
        local _type = type(self)

        if not self.model then
            error(""..(_type)..": trying to create entity without model, please use the model decorator to set the model")
        end

        if self.abstract and self.model:find("UtilityNet") and not _leap_internal_is_operator(self,  BaseEntityOneSync) then
            error(""..(type(self))..": trying to create a BasicEntity but using a BaseEntityOneSync decorator, please extend BasicEntityOneSync (vehicle, ped, object)")
        end

        options.rotation = options.rotation or rotation
        options.abstract = options.abstract or self.abstract

        local id = UtilityNet.CreateEntity(self.model, coords, options)
        local state = UtilityNet.State(id)
        local client = setmetatable({id = id, __type = _type}, client_rpc_mt)

        self:init(id, state, client)
        Entities:add(self)
        
                
        Citizen.SetTimeout(1, function()
            self:callOnAll("OnAwake")
            self:callOnAll("OnSpawn")
            self:callOnAll("AfterSpawn")
        end)
    end, "create|coords,rotation,options|"),

    getCoords = leap.registerfunc(function(self)
        if self.id then
            return UtilityNet.GetEntityCoords(self.id)
        end
    end, "getCoords||r"),

    getCoordsOffset = leap.registerfunc(function(self, offset)
        local pos = self:getCoords()
        local rot = self:getRotation()

        return GetOffsetFromPositionInWorldCoords(pos, rot, offset)
    end, "getCoordsOffset|offset|r"),

    setCoords = leap.registerfunc(function(self, coords)
        if self.id then
            UtilityNet.SetEntityCoords(self.id, coords)
        end
    end, "setCoords|coords|"),

    getRotation = leap.registerfunc(function(self)
        if self.id then
            return UtilityNet.GetEntityRotation(self.id) or vector3(0, 0, 0)
        end
    end, "getRotation||r"),

    setRotation = leap.registerfunc(function(self, rotation)
        if self.id then
            UtilityNet.SetEntityRotation(self.id, rotation)
        end
    end, "setRotation|rotation|"),

    attachTo = leap.registerfunc(function(self, target, bone, pos, rot, options)if _type(target) ~= "table" and not _leap_internal_is_operator(target, BaseEntity) and type(target) ~= "number" then error('target: must be (BaseEntity | number) or a derived class but got '..type(target)..'', 2) end;if bone == nil then bone = 0 end;if pos == nil then pos = vec3(0, 0, 0) end;if rot == nil then rot = vec3(0, 0, 0) end;if options == nil then options = {} end;
        if not self.id then
            return
        end

        local softPinning = options.useSoftPinning or false
        local collision = options.collision or false
        local rotationOrder = options.rotationOrder or 1
        local syncRot = options.syncRot ~= false

        if type(target) == "number" then
            UtilityNet.AttachToNetId(self.id, target, bone, pos, rot, softPinning, collision, rotationOrder, syncRot)
        else
            UtilityNet.AttachToEntity(self.id, target.id, bone, pos, rot, softPinning, collision, rotationOrder, syncRot)
        end
    end, "attachTo|target,bone,pos,rot,options|"),

    detach = leap.registerfunc(function(self)
        if self.id then
            UtilityNet.DetachEntity(self.id)
        end
    end, "detach||"),

    addChild = leap.registerfunc(function(self, name, child)if type(name) ~= "string" then error('name: must be (string) but got '..type(name)..'', 2) end;if _type(child) ~= "table" and not _leap_internal_is_operator(child, BaseEntity) then error('child: must be (BaseEntity) or a derived class but got '..type(child)..'', 2) end;
        if not child.id then
            error(""..(type(self))..": trying to add a child that hasnt been created yet")
        end

        local exist = table.find(self.children, child)
        if exist then
            return
        end
        
        local _root = self        
        while _root.parent do
            _root = _root.parent
        end
        
        child.parent = self
        child.root = _root

        child.state.parent = self.id
        child.state.root = _root.id

        if self.children == EMPTY_CHILDREN then
            self.children = {}
        end

        self.children[name] = child

        if not self.state.children then
            self.state.children = {[name] = child.id}
        else
            self.state.children[name] = child.id
        end
    end, "addChild|name,child|"),

    removeChild = leap.registerfunc(function(self, childOrName)if _type(childOrName) ~= "table" and not _leap_internal_is_operator(childOrName, BaseEntity) and type(childOrName) ~= "string" then error('childOrName: must be (BaseEntity | string) or a derived class but got '..type(childOrName)..'', 2) end;
        if type(childOrName) == "string" then
            self.children[childOrName] = nil
            self.state.children[childOrName] = nil
        else
            local path = nil

            for name, child in pairs(self.children) do
                if child == childOrName then
                    path = name
                    break
                end
            end
            
            if not path and self.state.children then
                for name, id in pairs(self.state.children) do
                    if id == childOrName.id then
                        path = name
                        break
                    end
                end
            end

            if not path then
                return
            end
            
            if self.state.children then
                self.state.children[path] = nil
            end

            self.children[path] = nil
        end
    end, "removeChild|childOrName|"),

    getChild = leap.registerfunc(function(self, path)if type(path) ~= "string" then error('path: must be (string) but got '..type(path)..'', 2) end;
        if path:find("/") then
            local child = self

            for str in path:gmatch("([^/]+)") do
                if not child or not child.children then
                    return nil
                end

                child = child.children[str]
            end

            return child
        end

        return self.children[path]
    end, "getChild|path|r"),

    getChildBy = leap.registerfunc(function(self, key, value)if type(key) ~= "string" then error('key: must be (string) but got '..type(key)..'', 2) end;
        for name, child in pairs(self.children) do
            if type(value) == "function" then
                if value(child[key]) then
                    return child
                end
            else
                if child[key] == value then
                    return child
                end
            end
        end

        return nil
    end, "getChildBy|key,value|r"),

    getChildrenBy = leap.registerfunc(function(self, key, value)if type(key) ~= "string" then error('key: must be (string) but got '..type(key)..'', 2) end;
        local children = {}

        for name, child in pairs(self.children) do
            if type(value) == "function" then
                if value(child[key]) then
                    children[name] = child
                end
            else
                if child[key] == value then
                    children[name] = child
                end
            end
        end

        return children
    end, "getChildrenBy|key,value|r")
}, {});BaseEntity = skipSerialize(BaseEntity, {"plugins", "children", "parent", "id", "state", "main", "isPlugin"}) or BaseEntity;

_leap_internal_classBuilder("BaseEntityOneSync",{
    netId = nil,
    spawned = false,
    
    constructor = leap.registerfunc(function(self, coords, rotation, options)
        if not self.abstract and not (self.model or ""):find("UtilityNet") then
            error(""..(type(self))..": trying to create a BasicEntityOneSync without an allowed decorator (vehicle, ped, object)")
        end

        BaseEntity.__prototype.constructor(self,coords, rotation, options)

                   
        rpc(self, self._askPermission, true)
        rpc(self, self._created, true)
    end, "constructor|coords,rotation,options|"),

    callOnAll = leap.registerfunc(function(self, ...)
        if not self.netId then
            return
        end

        BaseEntity.__prototype.callOnAll(self,...)
    end, "callOnAll||"),

    _created = leap.registerfunc(function(self, netId)
        local _leap_internal_status, _leap_internal_result = pcall(function()
            self.obj = NetworkGetEntityFromNetworkId(netId)
            self.netId = netId
            self.state.netId = netId

            UtilityNet.AttachToNetId(self.id, netId, 0, vec3(0,0,0), vec3(0,0,0), false, false, 1, true)

            SetEntityOrphanMode(self.obj, 2)

                    
            Citizen.SetTimeout(1, function()
                self:callOnAll("OnAwake")
                self:callOnAll("OnSpawn")
                self:callOnAll("AfterSpawn")
            end)
        end) if not _leap_internal_status then local  e = _leap_internal_result;
            self.spawned = false
            error("Created: Client "..source.." passed an invalid netId "..netId)
         elseif _leap_internal_result ~= nil then return _leap_internal_result end;
    end, "_created|netId|"),

    setCoords = leap.registerfunc(function(self, coords)
        if self.obj and DoesEntityExist(self.obj) then
            SetEntityCoords(self.obj, coords)
        end

        BaseEntity.__prototype.setCoords(self,coords)
    end, "setCoords|coords|"),

    setRotation = leap.registerfunc(function(self, rotation)
        if self.obj and DoesEntityExist(self.obj) then
            SetEntityRotation(self.obj, rotation.x, rotation.y, rotation.z, 2, true)
        end

        BaseEntity.__prototype.setRotation(self,rotation)
    end, "setRotation|rotation|"),

    detach = leap.registerfunc(function(self)
        BaseEntity.__prototype.detach(self)

        if self.netId then
            UtilityNet.AttachToNetId(self.id, self.netId, 0, vec3(0, 0, 0), vec3(0, 0, 0), false, false, 1, true)
        end
    end, "detach||"),

    destroy = leap.registerfunc(function(self)
        BaseEntity.__prototype.destroy(self)
        self:destroyNetId()
    end, "destroy||"),

    destroyNetId = leap.registerfunc(function(self)
        if not self.spawned then
            return
        end

        self:callOnAll("OnDestroy")

        local entity = NetworkGetEntityFromNetworkId(self.netId)
        local exists = DoesEntityExist(entity)

        if UtilityNet.DoesUNetIdExist(self.id) then
            if exists then
                UtilityNet.SetEntityRotation(self.id, GetEntityRotation(entity))
            end
            UtilityNet.DetachEntity(self.id)

            self.state.netId = nil
            self.spawned = false
        end

        self.netId = nil
        self.obj = nil

        if exists then
            DeleteEntity(entity)
        end
    end, "destroyNetId||"),

    _askPermission = leap.registerfunc(function(self)
        if not self.spawned then
            self.spawned = true
            return true
        end
        
        return false
    end, "_askPermission||r")
}, BaseEntity)

AddEventHandler("Utility:Net:EntityDeleted", function(uNetId)
    local entity = Entities:get(uNetId)
    if entity and _leap_internal_is_operator(entity,  BaseEntityOneSync) then
        entity:destroy()
    end
end)

                 
AddEventHandler("entityRemoved", function(removed)
    for _, entity in pairs(Entities.list) do
        if _leap_internal_is_operator(entity,  BaseEntityOneSync) and entity.obj == removed then
            entity:destroyNetId()
            return
        end
    end
end)

RegisterNetEvent("Utility:Net:RemoveStateListener", function(uNetId, __source)
    if not source then
        source = __source
    end

    if UtilityNet.DoesUNetIdExist(uNetId) then
        local entity = Entities:get(uNetId)
        if entity and _leap_internal_is_operator(entity,  BaseEntityOneSync) then
            Citizen.Wait(100)
            local listeners = exports["utility_lib"]:GetEntityListeners(uNetId)
    
            if not listeners or #listeners == 0 then
                entity:destroyNetId()
            end
        end
    end
end)



 
 
IsServer = true
IsClient = false
local disableTimeoutNext = false

 
 GetCallbacks = leap.registerfunc(function()
    return callbacks
end, "GetCallbacks||r");GetCallbacks = rpc(GetCallbacks, true) or GetCallbacks;

GenerateCallbackId = leap.registerfunc(function()
    return "cb"..GetHashKey(tostring(math.random()) .. GetGameTimer())
end, "GenerateCallbackId||r")

AwaitCallback = leap.registerfunc(function(name, cid, id)
    local p = promise.new() 

    if not disableTimeoutNext then
        Citizen.SetTimeout(5000, function()
            if p.state == 0 then
                warn("Client callback "..(name).."("..(tostring(id))..") sended to "..(tostring(cid)).." timed out")
                p:reject({})
            end
        end)
    else
        disableTimeoutNext = false
    end

    local eventHandler = nil

               
    RegisterNetEvent(name)
    eventHandler = AddEventHandler(name, leap.registerfunc(function(_id, data)
        if _id ~= id then return end

        Citizen.SetTimeout(1, leap.registerfunc(function()
            RemoveEventHandler(eventHandler)
        end, tostring("Citizen.SetTimeout").."||"))
        p:resolve(data)
    end, "AddEventHandler|_id,data|"))

    return p
end, "AwaitCallback|name,cid,id|r")

local await = setmetatable({}, {
    __index = leap.registerfunc(function(self, key)
        local name = namespace.."Client:"..key

        return function(cid, ...)if type(cid) ~= "number" and type(cid) ~= "table" then error('cid: must be (number | table) but got '..type(cid)..'', 2) end;
            
            if type(cid) == "table" then
                local promises = {}

                for k,v in ipairs(cid) do
                    local id = GenerateCallbackId()
                    local p = AwaitCallback(name, cid, id)
                    TriggerClientEvent(name, cid, id, ...)

                    table.insert(promises, p)
                end

                local returns = Citizen.Await(promise.all(promises))
                local retByCid = {}

                for k,v in ipairs(returns) do
                    retByCid[cid[k]] = v
                end

                return retByCid
            else
                local id = GenerateCallbackId()
                local p = AwaitCallback(name, cid, id)
                TriggerClientEvent(name, cid, id, ...)

                return table.unpack(Citizen.Await(p))
            end
        end
    end, "__index|self,key|r")
})

Client = setmetatable({
    DisableTimeoutForNext = leap.registerfunc(function()
        disableTimeoutNext = true
    end, "DisableTimeoutForNext||")
}, {
    __index = leap.registerfunc(function(self, key)
        local name = namespace.."Client:"..key

        if key == "await" then
            return await
        else
            return function(cid, ...)if type(cid) ~= "number" and type(cid) ~= "table" then error('cid: must be (number | table) but got '..type(cid)..'', 2) end;
                if type(cid) == "table" then
                    for k,v in ipairs(cid) do
                        TriggerClientEvent(name, v, ...)
                    end
                else
                    TriggerClientEvent(name, cid, ...)
                end
            end
        end
    end, "__index|self,key|r"),
})