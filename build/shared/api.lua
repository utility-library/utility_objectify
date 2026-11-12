if not leap then leap={}end;if not leap.deserialize then leap.deserialize=function(a,b)b=b or{}if b[a]then return b[a]end;local c=_type(a)if c~="table"or not a.__type then if c=="table"then if type(a.x)=="number"and type(a.y)=="number"then if type(a.z)=="number"then if type(a.w)=="number"then return vector4(a.x,a.y,a.z,a.w)else return vector3(a.x,a.y,a.z)end else return vector2(a.x,a.y)end else local d={}b[a]=d;for e,f in pairs(a)do d[e]=leap.deserialize(f,b)end;return d end else return a end end;local g=_G[a.__type]if not g then error("Class '"..a.__type.."' not found",2)end;g.__skipNextConstructor=true;local h=g()b[a]=h;if h.deserialize then h:deserialize(a)else for e,f in pairs(a)do if e~="__type"then h[e]=leap.deserialize(f,b)end end end;return h end end;if not leap.serialize then local i={}local j={}local k={__stack=true,__parent=true,super=true}local function l(m,n,o,h)local p={}for q=n,#m do local r=m[q]p[#p+1]=r.key.."<"..type(r.obj)..">"end;p[#p+1]=o.."<"..type(h)..">"return table.concat(p,".")end;local function s(h,o)local t=i[h]if t then error("leap.serialize: circular serialization loop detected: "..l(j,t,o,h),0)end;local u=#j+1;j[u]={obj=h,key=o}i[h]=u end;local function v(h)i[h]=nil;j[#j]=nil end;local function w(a)local x=a.__ignoreList;if not x then return k end;local y=table.clone(k)for e,f in pairs(x)do y[e]=f end;return y end;leap.serialize=function(a,b,o)b=b or{}o=o or"root"local c=_type(a)if c~="table"then return a end;local z=b[a]if z then return z end;s(a,o)local A,B=pcall(function()if a.serialize then local C={}b[a]=C;local D=a.serialize(a)if D==nil then b[a]=nil;return nil end;if type(D)~="table"then error("leap.serialize: custom serialize method must return a table",2)end;for e,f in pairs(D)do C[e]=leap.serialize(f,b,e)end;C.__type=a.__type;return C end;local d=_leap_internal_deepcopy(a,b,w(a),true)b[a]=d;return d end)v(a)if not A then error(B,2)end;return B end end;if not skipSerialize then skipSerialize=function(E,x)if _type(E)~="table"then error("skipSerialize: #1 passed argument must be a class, but got "..type(E),2)end;if not E.__prototype.__ignoreList then E.__prototype.__ignoreList={}end;if _type(x)=="table"then for e,f in pairs(x)do E.__prototype.__ignoreList[f]=true end elseif _type(x)=="string"then E.__prototype.__ignoreList[x]=true else error("skipSerialize: #2 passed argument must be a table or a string, but got "..type(x),2)end end end;if not leap.fsignature then leap.fsignature=function(F)if _type(F)~="function"then error("leap.fsignature: passed argument must be a function, but got ".._type(F),2)end;if not __leap__introspection then return nil end;return __leap__introspection[F]end end;if not leap.registerfunc then leap.registerfunc=function(F,G)if not __leap__introspection then __leap__introspection=setmetatable({},{__mode="k"})end;__leap__introspection[F]=G;return F end end;if not leap.minimal then leap.minimal=false end;if not table.clone then table.clone=function(H)local d={}for e,f in pairs(H)do d[e]=f end;return d end end;if not _leap_internal_deepcopy then _leap_internal_deepcopy=function(H,I,J,K)if _type(H)~="table"then return H end;I=I or{}if I[H]then return I[H]end;local L=table.clone(H)I[H]=L;for e,f in next,H do if J and J[e]then L[e]=nil else local M=_type(f)if M=="function"and K then L[e]=nil else if M=="table"then if f.__type~=nil and getmetatable(f)then L[e]=leap.serialize(f,I,e)else L[e]=_leap_internal_deepcopy(f,I,J,K)end else L[e]=f end end end end;return L end end;if not _type then _type=type;type=function(N)local O=_type(N)if O=="table"and N.__type then return N.__type else return O end end end;if not _leap_internal_classBuilder then _leap_internal_classBuilder=function(a,b,c)b._leap_internal_decorators={}if not c then error("ExtendingNotDefined: "..a.." tried to extend a class that is not defined",2)end;if c.__prototype then b.__parent=c end;local d={__cache={},__newindex=function(e,f,g)rawset(e,f,g)getmetatable(e).__cache[f]=nil end}setmetatable(b,d)local h=b;local i={}while h do for f,g in next,h do if not i[f]then if _type(g)=="table"and f:sub(1,5)~="_leap"and f:sub(1,2)~="__"then i[f]=h end end end;if not h.__parent then break end;h=h.__parent.__prototype end;local j={__index=function(self,k)if not k then return nil end;if k:sub(1,2)=="__"then return rawget(b,k)end;local l=getmetatable(b).__cache;local h=b;if not l[k]then while h do if rawget(h,k)~=nil then l[k]=h;break end;if not h.__parent then return nil end;h=h.__parent.__prototype end else end;local h=l[k]return h[k]end,__gc=function(self)if self.destructor then self:destructor()end end,__tostring=function(self)if self.toString then return self:toString()else local m=""if not leap.minimal then for f,g in pairs(self)do if f~="super"and f:sub(1,5)~="_leap"and f:sub(1,2)~="__"then local n=_type(g)if n~="function"then local o=g;if n=="table"then if g.__type then o="<"..g.__type..":"..("%p"):format(g)..">"else o=tostring(g)end end;if n=="string"then o='"'..g..'"'end;m=m..f..": "..tostring(o)..", "end end end;m=m:sub(1,-3)end;return"<"..self.__type..":"..("%p"):format(self).."> "..m end end}_G[a]=setmetatable({__type=a,__prototype=b},{__index=function(self,f)local p=j.__index(self,f)if type(p)=="function"then return function(q,...)if _type(q)=="table"and q.__type==self.__type then return p(nil,...)else return p(q,...)end end else return p end end,__newindex=function(self,f,g)if f:sub(1,2)=="__"then rawset(self,f,g)else error("attempt to assign class property '"..f.."' directly, please instantiate the class before assigning any properties",2)end end,__call=function(self,...)local r={__type=self.__type}for k,s in pairs(i)do r[k]=_leap_internal_deepcopy(s[k])end;setmetatable(r,j)local h=b;while h do if h._leap_internal_decorators then for t,u in pairs(h._leap_internal_decorators)do local v=r[u.name]local w=function(...)return v(r,...)end;leap.registerfunc(w,leap.fsignature(v))if not _G[u.decoratorName]then error("Decorator "..u.decoratorName.." does not exist",2)end;r[u.name]=_G[u.decoratorName](r,w,table.unpack(u.args))or v end end;if not h.__parent then break end;h=h.__parent.__prototype end;if not self.__skipNextConstructor then local x=r.constructor;if x then local y,z=pcall(x,r,...)if not y then error(z,2)end end end;self.__skipNextConstructor=nil;return r end})end;_leap_internal_classBuilder("Error",{constructor=function(self,A)self.message=A end,toString=function(self)return type(self)..": "..self.message end},{})end;if not _leap_internal_is_operator then _leap_internal_is_operator=function(r,B)if not r or not B then return false end;if _type(r)~="table"then return _type(r)==type(B)end;if _type(B)~="table"then error("leap.is_operator: #2 passed argument must be a class, but got ".._type(B),2)end;if r.__prototype then error("leap.is_operator: #1 passed argument must be a class instance, but got class",2)end;local C=r;while C and C.__type~=B.__type do if C.__parent or C.__prototype.__parent then C=C.__parent or C.__prototype.__parent else return false end end;return true end end; 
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
                end, {args={{name = "_class"},{name = "model"},{name = "abstract"},},name=v,has_return=true,})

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
end, {args={},name="model",})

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
end, {args={{name = "_class"},{name = "plugin"},},name="plugin",})

local  registerOneSyncEntity = leap.registerfunc(function(_class, _type, _model)
    if type(_model) == "table" then
        for k,v in pairs(_model) do
            _model[k] = "UtilityNet:".._type..":"..v
        end

        model(_class, _model, true)
    else
        model(_class, "UtilityNet:".._type..":".._model, true)
    end
end, {args={{name = "_class"},{name = "_type"},{name = "_model"},},name="registerOneSyncEntity",})

vehicle = leap.registerfunc(function(_class, _model)
    registerOneSyncEntity(_class, "Veh", _model)
end, {args={{name = "_class"},{name = "_model"},},name="vehicle",})

ped = leap.registerfunc(function(_class, _model)
    registerOneSyncEntity(_class, "Ped", _model)
end, {args={{name = "_class"},{name = "_model"},},name="ped",})

object = leap.registerfunc(function(_class, _model)
    registerOneSyncEntity(_class, "Obj", _model)
end, {args={{name = "_class"},{name = "_model"},},name="object",})

state = leap.registerfunc(function(self, fn, key, value)
    if not self.listenedStates then
        self.listenedStates = {}
    end

    if not self.listenedStates[key] then
        self.listenedStates[key] = {}
    end

    table.insert(self.listenedStates[key], {
        fn = fn,
        value = value
    })
end, {args={{name = "self"},{name = "fn"},{name = "key"},{name = "value"},},name="state",})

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
end, {args={{name = "self"},{name = "fn"},{name = "key"},{name = "ignoreRendering"},},name="event",})



 
 
_leap_internal_classBuilder("EntitiesSingleton",{
    list = {},

    constructor = leap.registerfunc(function(self)
        self.list = {}
    end, {args={},name="constructor",}),

    add = leap.registerfunc(function(self, entity)if _type(entity) ~= "table" and not _leap_internal_is_operator(entity, BaseEntity) then error('entity: must be (BaseEntity) or a derived class but got '..type(entity)..'', 2) end;
        self.list[entity.id] = entity
    end, {args={{name = "entity"},},name="add",}),

    createByName = leap.registerfunc(function(self, name)if type(name) ~= "string" then error('name: must be (string) but got '..type(name)..'', 2) end;
        return _G[name]()
    end, {args={{name = "name"},},name="createByName",has_return=true,}),

    remove = leap.registerfunc(function(self, entity)if _type(entity) ~= "table" and not _leap_internal_is_operator(entity, BaseEntity) then error('entity: must be (BaseEntity) or a derived class but got '..type(entity)..'', 2) end;
        self.list[entity.id] = nil
    end, {args={{name = "entity"},},name="remove",}),

    get = leap.registerfunc(function(self, id)if type(id) ~= "number" then error('id: must be (number) but got '..type(id)..'', 2) end;
        return self.list[id]
    end, {args={{name = "id"},},name="get",has_return=true,}),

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
    end, {args={{name = "caller"},{name = "id"},{name = "timeout"},},name="waitFor",has_return=true,}),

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
    end, {args={{name = "key"},{name = "value"},},name="getBy",has_return=true,}),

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
    end, {args={{name = "key"},{name = "value"},},name="getAllBy",has_return=true,})
}, {})

Entities = EntitiesSingleton()



 
local exposedEntitiesRpcs = {}        
local callbacks = {}
local namespace = (Config?.Namespace or GetCurrentResourceName()) .. ":"

SetRPCNamespace = leap.registerfunc(function(_namespace)
    namespace = _namespace
end, {args={{name = "_namespace"},},name="SetRPCNamespace",})

if not IsDuplicityVersion() then
    callbacks["GetCallbacks"] = true
end

local  rpc_hasreturn = leap.registerfunc(function(fn, _return)
    local sig = leap.fsignature(fn)
    return (function()if _return ~= nil then return  _return else return  sig.has_return end;end)()
end, {args={{name = "fn"},{name = "_return"},},name="rpc_hasreturn",has_return=true,})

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
end, {args={{name = "id"},},name="rpc_function",})

local  checkRPCExposure = leap.registerfunc(function(ogname, source, classLabel, methodName)
    if not exposedEntitiesRpcs[classLabel] or not exposedEntitiesRpcs[classLabel][methodName] then
        error(""..(ogname).."("..(source).."): Class "..(classLabel).." doesn't expose "..(methodName).."")
        return false
    end

    return true
end, {args={{name = "ogname"},{name = "source"},{name = "classLabel"},{name = "methodName"},},name="checkRPCExposure",has_return=true,})

local  callRPC = leap.registerfunc(function(target, method, ...)
    return target[method](target, ...)
end, {args={{name = "target"},{name = "method"},},name="callRPC",has_return=true,})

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
    end, {args={{name = "id"},},name="leap.registerfunc",has_return=true,}), sig)

    rpc_function(_fn, _return)

    if IsServer then
        if rpc_hasreturn(fn, _return) then
            TriggerClientEvent(namespace.."RegisterCallback", -1, sig.name)         
        end
    end

    sig.name = ogname
end, {args={},name="rpc_entity",})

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
end, {args={{name = "fn"},{name = "_return"},{name = "c"},},name="rpc",})

srpc = leap.registerfunc(function(fn, _return, c)
    if IsServer then
        rpc(fn, _return, c)
    end
end, {args={{name = "fn"},{name = "_return"},{name = "c"},},name="srpc",})

crpc = leap.registerfunc(function(fn, _return, c)
    if IsClient then
        rpc(fn, _return, c)
    end
end, {args={{name = "fn"},{name = "_return"},{name = "c"},},name="crpc",})



 
if not IsDuplicityVersion() then
 
 
IsServer = false
IsClient = true

local callbacksLoaded = false

local  CombineHooks = leap.registerfunc(function(self, methodName, beforeName, afterName, existanceCheck)
    local main = self[methodName]

    self[methodName] = leap.registerfunc(function(...)
        local before = self[beforeName]
        local after = self[afterName]
    
        if existanceCheck then
            if self:isAlive() and before then before(self, ...) end
            if self:isAlive() and main then main(self, ...) end
            if self:isAlive() and after then return after(self, ...) end
        else
            if before then before(self, ...) end
            if main then main(self, ...) end
            if after then return after(self, ...) end
        end
    end, {args={{name = "self"},{name = "methodName"},{name = "beforeName"},{name = "afterName"},{name = "existanceCheck"},},name=methodName,has_return=true,})
end, {args={},name="CombineHooks",})

local server_rpc_mt, server_plugin_rpc_mt, children_mt = nil  
server_rpc_mt = {
    __index = leap.registerfunc(function(self, key)
                
        if key == "plugins" then
            local id = rawget(self, "id")
            local __type = rawget(self, "__type")

            local plugins = setmetatable({id = id, __type = __type}, server_plugin_rpc_mt)
            rawset(self, "plugins", plugins)  
            return plugins
        end

        local method = self.__type .. "." .. key

        local fn = leap.registerfunc(function(...)
            local first = ...        
            local selfCall = first and type(first) == self.__type and first.id == self.id

            if selfCall then
                return Server[method](self.id, select(2, ...))
            else
                return Server[method](self.id, ...)
            end
        end, {args={{name = "self"},{name = "key"},},name="fn",has_return=true,})

        rawset(self, key, fn)  
        return fn
    end, {args={},name="__index",has_return=true,}),
    __newindex = leap.registerfunc(function(self, key, value)
        error("You can't register server methods from the client, please register them from the server using the rpc decorator!")
    end, {args={{name = "self"},{name = "key"},{name = "value"},},name="__newindex",})
}

server_plugin_rpc_mt = {
    __index = leap.registerfunc(function(self, key)
                    
        local proxy = setmetatable({
            id = self.id,
            __type = self.__type .. "." .. key
        }, server_rpc_mt)

        rawset(self, key, proxy)  
        return proxy
    end, {args={{name = "self"},{name = "key"},},name="__index",has_return=true,}),

    __newindex = leap.registerfunc(function()
        error("You can't register server methods from the client, please register them from the server using the rpc decorator!")
    end, {args={},name="__newindex",})
}

children_mt = {
    __mode = "v",

    getEntity = leap.registerfunc(function(self, name)
         
        if rawget(self, "child_"..name) then
            return rawget(self, "child_"..name)
        end

        if not self._parent.state.children then
            return nil
        end

        if not self._parent.state.children[name] then
            return nil
        end

        local _leap_internal_status, _leap_internal_result = pcall(function() 
            local entity = Entities:waitFor(self._parent, self._parent.state.children[name])
            entity.parent = self._parent

            rawset(self, "child_"..name, entity)
            
            return entity
        end) if not _leap_internal_status then local  e = _leap_internal_result; 
            if e:find("not found") then
                error(""..(type(self._parent))..": Child "..(name).." ("..(self._parent.state.children[name])..") not found", 2)
            end
         elseif _leap_internal_result ~= nil then return _leap_internal_result end;
    end, {args={{name = "self"},{name = "name"},},name="getEntity",has_return=true,}),

    __pairs = leap.registerfunc(function(self)
        if not self._parent.state.children then
            return leap.registerfunc(function() end, {args={{name = "self"},},name="__pairs",has_return=true,})
        end

        local meta = getmetatable(self)

        return function(t, k)
            local k,v = next(self._parent.state.children, k)
            if not v or not k then return nil end

            local entity = meta.getEntity(self, k)

            if entity then
                return k, entity
            end
        end
    end, {args={{name = "t"},{name = "k"},},name="__pairs",has_return=true,}),

    __tostring = leap.registerfunc(function(self)
        if not self._parent.state.children then
            return "[]"
        end

        return json.encode(self._parent.state.children)
    end, {args={{name = "self"},},name="__tostring",has_return=true,}),

    __ipairs = leap.registerfunc(function(self)
        local meta = getmetatable(self)
        return meta.__pairs(self)
    end, {args={{name = "self"},},name="__ipairs",has_return=true,}),

    __len = leap.registerfunc(function(self)
        if not self._parent.state.children then
            return 0
        end

        return #self._parent.state.children
    end, {args={{name = "self"},},name="__len",has_return=true,}),

    __index = leap.registerfunc(function(self, key)
        local meta = getmetatable(self)
        return meta.getEntity(self, key)
    end, {args={{name = "self"},{name = "key"},},name="__index",has_return=true,})
}

 _leap_internal_classBuilder("BaseEntity",
  {
    server = nil,
    children = nil,
    __stateChangeHandler = nil,
    __destroyed = false,

    constructor = leap.registerfunc(function(self)
        CombineHooks(self, "OnSpawn", "_BeforeOnSpawn", "_AfterOnSpawn", true)
        CombineHooks(self, "OnDestroy", "_BeforeOnDestroy", "_AfterOnDestroy")
    end, {args={},name="constructor",}),

    
      _OnParentChange = leap.registerfunc(function(self, parent, load)
        if load then return end

        if parent then
            self.parent = Entities:waitFor(self, parent)
        else
            self.parent = nil
        end
    end, {args={{name = "parent"},{name = "load"},},name="_OnParentChange",}),

    
      _OnRootChange = leap.registerfunc(function(self, root, load)
        if load then return end

        if root then
            self.root = Entities:waitFor(self, root)
        else
            self.root = nil
        end
    end, {args={{name = "root"},{name = "load"},},name="_OnRootChange",}),

    _BeforeOnSpawn = leap.registerfunc(function(self)
        if self.isPlugin then
            self.server = setmetatable({id = self.id, __type = self.main.__type.."."..self.__type}, server_rpc_mt)
            local plugins = setmetatable({id = self.id, __type = self.main.__type}, server_plugin_rpc_mt)
            rawset(self.server, "plugins", plugins)  
        else
            self.server = setmetatable({id = self.id, __type = self.__type}, server_rpc_mt)
        end

        self.children = setmetatable({_parent = self}, children_mt)

        if self.state.parent then
            self.parent = Entities:waitFor(self, self.state.parent)
        end

        if self.state.root then
            self.root = Entities:waitFor(self, self.state.root)
        end

        if not self.isPlugin then
            Entities:add(self)
        end

                     
        if self.isPlugin then
            self.obj = self.main.obj
        end
    end, {args={},name="_BeforeOnSpawn",}),

    _AfterOnSpawn = leap.registerfunc(function(self)
        local  onStateChange = leap.registerfunc(function(listeners, value, initial)
            for _, data in pairs(listeners) do
                if data.value ~= nil then
                    if value ~= data.value then
                        goto continue_1
                    end
                end

                data.fn(value, initial) ::continue_1::
            end
        end, {args={{name = "listeners"},{name = "value"},{name = "initial"},},name="onStateChange",})

        if self.listenedStates and next(self.listenedStates) then
            for key, listeners in pairs(self.listenedStates) do
                Citizen.CreateThread(leap.registerfunc(function()
                    onStateChange(listeners, self.state[key], true)
                end, {args={},name="Citizen.CreateThread",}))
            end

            self.__stateChangeHandler = UtilityNet.AddStateBagChangeHandler(self.id, leap.registerfunc(function(key, value)
                local listeners = self.listenedStates[key]

                if listeners then
                    onStateChange(listeners, value, false)
                end
            end, {args={{name = "key"},{name = "value"},},name="UtilityNet.AddStateBagChangeHandler",}))
        end
    end, {args={},name="_AfterOnSpawn",}),

    _BeforeOnDestroy = leap.registerfunc(function(self)
        self.state = setmetatable({}, {
            __index = leap.registerfunc(function(_, key)
                error(""..(type(self)).."("..(tostring(self.id)).."): tried to read state."..(tostring(key)).." after the entity was destroyed, please check entity existance first", 2)
            end, {args={{name = "_"},{name = "key"},},name="__index",}),
            __newindex = leap.registerfunc(function(_, key)
                error(""..(type(self)).."("..(tostring(self.id)).."): tried to write state."..(tostring(key)).." after the entity was destroyed, please check entity existance first", 2)
            end, {args={{name = "_"},{name = "key"},},name="__newindex",})
        })
    end, {args={},name="_BeforeOnDestroy",}),

    _AfterOnDestroy = leap.registerfunc(function(self)
        self.__destroyed = true

        if self.__stateChangeHandler then
            UtilityNet.RemoveStateBagChangeHandler(self.__stateChangeHandler)
        end

        if not self.isPlugin then
            Entities:remove(self)
        end
    end, {args={},name="_AfterOnDestroy",}),

    getChild = leap.registerfunc(function(self, path)if type(path) ~= "string" then error('path: must be (string) but got '..type(path)..'', 2) end;
        local _leap_internal_status, _leap_internal_result = pcall(function() 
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
        end) if not _leap_internal_status then local  e = _leap_internal_result; 
            if e:find("not found") then
                error(""..(type(self))..":getChild: Child at path \""..(path).."\" not found", 2)
            end
         elseif _leap_internal_result ~= nil then return _leap_internal_result end;
    end, {args={{name = "path"},},name="getChild",has_return=true,}),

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
    end, {args={{name = "key"},{name = "value"},},name="getChildBy",has_return=true,}),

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
    end, {args={{name = "key"},{name = "value"},},name="getChildrenBy",has_return=true,}),

    getCoords = leap.registerfunc(function(self)
        return GetEntityCoords(self.obj)
    end, {args={},name="getCoords",has_return=true,}),

    getCoordsOffset = leap.registerfunc(function(self, offset)
        return GetOffsetFromEntityInWorldCoords(self.obj, offset)
    end, {args={{name = "offset"},},name="getCoordsOffset",has_return=true,}),

    setCoords = leap.registerfunc(function(self, coords)
        if self.id then
            UtilityNet.SetEntityCoords(self.id, coords)
        end
    end, {args={{name = "coords"},},name="setCoords",}),

    getRotation = leap.registerfunc(function(self)
        return GetEntityRotation(self.obj)
    end, {args={},name="getRotation",has_return=true,}),

    setRotation = leap.registerfunc(function(self, rotation)
        if self.id then
            UtilityNet.SetEntityRotation(self.id, rotation)
        end
    end, {args={{name = "rotation"},},name="setRotation",}),

    isAlive = leap.registerfunc(function(self)
        if self.isPlugin and not self.main:isAlive() then
            return false
        end

        return not self.__destroyed and DoesEntityExist(self.obj)
    end, {args={},name="isAlive",has_return=true,}),
}, {});BaseEntity = skipSerialize(BaseEntity, {"main", "isPlugin", "plugins", "server", "listenedStates"}) or BaseEntity;table.insert(BaseEntity.__prototype._leap_internal_decorators, {name = "_OnParentChange", decoratorName = "state", args = {"parent"}});table.insert(BaseEntity.__prototype._leap_internal_decorators, {name = "_OnRootChange", decoratorName = "state", args = {"root"}});

_leap_internal_classBuilder("BaseEntityOneSync",{
    constructor = leap.registerfunc(function(self)
        BaseEntity.__prototype.constructor(self)

        state(self, leap.registerfunc(function(attached)
            self:_OnAttachedChange(attached)
        end, {args={{name = "attached"},},name="state",}), "__attached")
    end, {args={},name="constructor",}),

    _GetAttachTarget = leap.registerfunc(function(self, attached)
        local start = GetGameTimer()

        while GetGameTimer() - start < 5000 and DoesEntityExist(self.obj) do
            if attached.params.isUtilityNet then
                local entity = Entities:get(attached.object)
                if entity and DoesEntityExist(entity.obj) then
                    return entity.obj
                end
            elseif NetworkDoesEntityExistWithNetworkId(attached.object) then
                return NetworkGetEntityFromNetworkId(attached.object)
            end

            Wait(0)
        end
    end, {args={{name = "attached"},},name="_GetAttachTarget",has_return=true,}),

    _OnAttachedChange = leap.registerfunc(function(self, attached)
        if not DoesEntityExist(self.obj) or not NetworkHasControlOfEntity(self.obj) then
            return
        end

        if not attached or (not attached.params.isUtilityNet and attached.object == self.netId) then
            DetachEntity(self.obj, true, true)
            return
        end

        local target = self:_GetAttachTarget(attached)
        if not target then
            return
        end

        local params = attached.params
        local bone = params.bone or 0

        if params.boneServer and params.boneServer > 0 then
            bone = IsEntityAPed(target) and GetPedBoneIndex(target, params.boneServer) or GetEntityBoneIndexByName(target, params.boneServer)
        end

        AttachEntityToEntity(self.obj, target, bone, params.pos, params.rot, false, params.useSoftPinning, params.collision, true, params.rotationOrder, params.syncRot)
    end, {args={{name = "attached"},},name="_OnAttachedChange",}),

    _CreateOneSyncEntity = leap.registerfunc(function(self, enttype)
        local _obj = nil

        if enttype == "Veh" then
            _obj = CreateVehicle(self.model, GetEntityCoords(self.obj), GetEntityHeading(self.obj), true, true)
        elseif enttype == "Ped" then
            _obj = CreatePed(self.model, GetEntityCoords(self.obj), GetEntityHeading(self.obj), true, true)
        elseif enttype == "Obj" then
            _obj = CreateObject(self.model, GetEntityCoords(self.obj), GetEntityHeading(self.obj), true, true)
        end

        if not _obj then
            error("OneSyncEntity: Failed to create entity for "..tostring(self.id)..", "..tostring(enttype).." is not an allowed type!")
            return
        end
        
        while not DoesEntityExist(_obj) do
            Wait(0)
        end

        local netid = NetworkGetNetworkIdFromEntity(_obj)
        self.server:_created(netid)
    end, {args={{name = "enttype"},},name="_CreateOneSyncEntity",}),

    _BeforeOnSpawn = leap.registerfunc(function(self)
        BaseEntity.__prototype._BeforeOnSpawn(self)

        local _type, model = self.model:match("^[^:]+:([^:]+):([^:]+)$")
        self.model = model 

        if not self.state.netId then
            local allowed = self.server:_askPermission()

            if allowed then
                self:_CreateOneSyncEntity(_type)

                while not self.state.netId do
                    Wait(0)
                end
            end
        end
        
        local start = GetGameTimer()
        while not NetworkDoesEntityExistWithNetworkId(self.state.netId) or not NetworkDoesNetworkIdExist(self.state.netId) do
            if not DoesEntityExist(self.obj) then
                self.__destroyed = true
                return
            end

            if GetGameTimer() - start > 5000 then
                if not self.state.netId then
                    self.__destroyed = true
                    return
                end

                error("BaseEntityOneSync("..tostring(type(self)).."): Failed to fetch entity from netId "..tostring(self.state.id).." after 5 seconds", 2)
                return
            end
            Wait(0)
        end
        
        self._obj = self.obj
        self.obj = NetworkGetEntityFromNetworkId(self.state.netId)
        self.netId = self.state.netId
    end, {args={},name="_BeforeOnSpawn",})
}, BaseEntity)

 
local disableTimeoutNext = false

SetRPCNamespace = leap.registerfunc(function(_namespace)
    namespace = _namespace
end, {args={{name = "_namespace"},},name="SetRPCNamespace",})

local GenerateCallbackId = leap.registerfunc(function()
    return "cb"..GetHashKey(GetPlayerName(-1) .. GetGameTimer())
end, {args={},name="GenerateCallbackId",has_return=true,})

local AwaitCallback = leap.registerfunc(function(name, id)
    local p = promise.new()    
   
    if not disableTimeoutNext then
        Citizen.SetTimeout(5000, function()
            if p.state == 0 then
                warn("Server callback "..(name).." ("..(tostring(id))..") timed out")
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
        end, {args={{name = "_id"},{name = "data"},},name="Citizen.SetTimeout",}))
        p:resolve(data)
    end, {args={},name="AddEventHandler",}))

    return p
end, {args={},name="AwaitCallback",has_return=true,})

Server = setmetatable({ 
    DisableTimeoutForNext = leap.registerfunc(function()
        disableTimeoutNext = true
    end, {args={},name="DisableTimeoutForNext",})
}, {
    __index = leap.registerfunc(function(self, key)
        local name = namespace.."Server:"..key

        return function(...)
                 
            while not callbacksLoaded and key ~= "GetCallbacks" do
                Wait(0)
            end

            if callbacks[key] then
                local id = GenerateCallbackId()
                local p = AwaitCallback(name, id)
                
                TriggerServerEvent(name, id, ...)
                return table.unpack(Citizen.Await(p))
            else
                TriggerServerEvent(name, ...)
            end
        end
    end, {args={{name = "self"},{name = "key"},},name="__index",has_return=true,}),
})

       
Citizen.CreateThreadNow(function()
    callbacks = Server.GetCallbacks()
    callbacksLoaded = true

    RegisterNetEvent(namespace.."RegisterCallback")
    AddEventHandler(namespace.."RegisterCallback", function(key)
        callbacks[key] = true
    end)
end)



 
 
local tag = "^3ObjectManagement^0"
local modelScripts = {}
local objectScripts = {}
local registeredObjects = {}
local tempObjectsProperties = {}          
local customHooks = {}
local globalEventModels = {}

               
local  FlagModelIfUsesRegisterHooks = leap.registerfunc(function(hashmodel, script)
    local prototype = script.__prototype

    if globalEventModels[hashmodel] or not (prototype.OnRegister or prototype.OnUnregister) then
        return
    end

    globalEventModels[hashmodel] = true
    UtilityNet.SetModelGlobalEvents(hashmodel)
end, {args={{name = "hashmodel"},{name = "script"},},name="FlagModelIfUsesRegisterHooks",})

local  GetScriptsForModel = leap.registerfunc(function(model)
    return modelScripts[model]
end, {args={{name = "model"},},name="GetScriptsForModel",has_return=true,})

local  _IsObjectScriptRegistered = leap.registerfunc(function(model, name)
    local scripts = GetScriptsForModel(model)
    if scripts then
        for k,v in ipairs(scripts) do
            if v.name == name then
                return true
            end
        end
    end
end, {args={{name = "model"},{name = "name"},},name="_IsObjectScriptRegistered",has_return=true,})

              
        
local  CreateTempObjectAndCallMethod = leap.registerfunc(function(uNetId, model, method, ...)
    local _model = type(model) == "string" and GetHashKey(model) or model
    local scripts = GetScriptsForModel(_model)
    
    local _self = nil
    local _oldNewIndex = nil

    if not scripts then
        return
    end
    
    for k,v in pairs(scripts) do
        if v.script.__prototype[method] then
            if not _self then
                _self = v.script()
                _self.state = UtilityNet.State(uNetId)
                _self.id = uNetId

                          
                            
                                   
                                   
                if tempObjectsProperties[uNetId] then
                    for k,v in pairs(tempObjectsProperties[uNetId]) do
                        _self[k] = v
                    end
                end

                local metatable = getmetatable(_self)
                _oldNewIndex = metatable.__newindex

                metatable.__newindex = leap.registerfunc(function(self, key, value)
                                    
                    if not tempObjectsProperties[uNetId] then
                        tempObjectsProperties[uNetId] = {}
                    end

                    tempObjectsProperties[uNetId][key] = value
                    rawset(self, key, value)
                end, {args={{name = "self"},{name = "key"},{name = "value"},},name="__newindex",})
            end

            _self[method](_self, ...)
        end
    end

    if _self then     
        local metatable = getmetatable(_self)
        metatable.__newindex = _oldNewIndex
    end
end, {args={},name="CreateTempObjectAndCallMethod",})

local  CallOnRegister = leap.registerfunc(function(uNetId, model, coords, rotation)
    registeredObjects[uNetId] = promise.new()
    CreateTempObjectAndCallMethod(uNetId, model, "OnRegister", coords, rotation)
    registeredObjects[uNetId]:resolve(true)
end, {args={{name = "uNetId"},{name = "model"},{name = "coords"},{name = "rotation"},},name="CallOnRegister",})

local  CreateObjectScriptInstance = leap.registerfunc(function(obj, scriptIndex, source)
    local model = nil
    local uNetId = nil
    local scripts = nil

    if type(obj) == "table" then
        model = obj.model
        uNetId = obj.netId
        scripts = obj.scripts
        obj = obj.obj
    else
        model = GetEntityModel(obj)
        uNetId = UtilityNet.GetUNetIdFromEntity(obj)
        scripts = GetScriptsForModel(model)
    end


    if not scripts then
        developer(tag, "Model ^4"..model.."^0 has no scripts, skipping script index "..scriptIndex)
        return
    end

    local script = scripts[scriptIndex]
    
        
    if objectScripts[obj][script.name] then
        developer("^1ObjectManagement^0", "Skipping ^1"..GetEntityArchetypeName(obj).."^0 since is already registered > ^5"..script.name.."^0 for "..obj)
        return
    end

    if source == "Registered" and Config?.ObjectManagementDebug?.Registered then
        developer(tag .. " ^2Registered^0", "Creating instance ^4"..GetEntityArchetypeName(obj).."^0 > ^5"..script.name.."^0 for "..obj)
    elseif source == "GetInstance" and Config?.ObjectManagementDebug?.GetInstance then
        developer(tag .. " ^3GetInstance^0", "Creating instance ^4"..GetEntityArchetypeName(obj).."^0 > ^5"..script.name.."^0 for "..obj)
    elseif source == "CreateInstances" and Config?.ObjectManagementDebug?.CreateInstances then
        developer(tag .. " ^6CreateInstances^0", "Creating instance ^4"..GetEntityArchetypeName(obj).."^0 > ^5"..script.name.."^0 for "..obj)
    end

                 

    if script.name ~= "main" then
                          
        script.script.__prototype.isPlugin = true
        script.script.__prototype.main = objectScripts[obj]["main"]
    end

    local instance = script.script()

    instance.state = UtilityNet.State(uNetId)
    instance.id = uNetId
    instance.obj = obj

    if script.name ~= "main" then
        local main = objectScripts[obj]["main"]

              
        script.script.__prototype.isPlugin = nil
        script.script.__prototype.main = nil

               
        instance.isPlugin = true
        instance.main = main

        main.plugins[script.name] = instance      
    end

                    
    if tempObjectsProperties[uNetId] then
        for k,v in pairs(tempObjectsProperties[uNetId]) do
            instance[k] = v
        end
    end

         
    for hookMethod, hook in pairs(customHooks) do
        if instance[hookMethod] and hook.exec then
            hook.exec(instance, name)
        end
    end

         
    objectScripts[obj][script.name] = instance

    return instance
end, {args={{name = "obj"},{name = "scriptIndex"},{name = "source"},},name="CreateObjectScriptInstance",has_return=true,})

local  CreateObjectScriptsInstances = leap.registerfunc(function(objInfo)
    if not objInfo.scripts then
        developer(tag, "Model ^4"..objInfo.model.."^0 has no scripts, skipping scripts instances creation")
        return false
    end
    
    objectScripts[objInfo.obj] = {}

    local model_name = GetEntityArchetypeName(objInfo.obj)

          
    local main = CreateObjectScriptInstance(objInfo, 1, "GetInstance")
    main.plugins = {}      
    main.model = model_name

    objectScripts[objInfo.obj]["main"] = main

            
    for k,v in ipairs(objInfo.scripts) do
        if v.name ~= "main" then
            objectScripts[objInfo.obj][v.name] = CreateObjectScriptInstance(objInfo, k, "CreateInstances")
            objectScripts[objInfo.obj][v.name].model = model_name
        end
    end

    return true
end, {args={{name = "objInfo"},},name="CreateObjectScriptsInstances",has_return=true,})

CallMethodForAllObjectScripts = leap.registerfunc(function(obj, method, ...)
    local model = nil
    local scripts = nil
    
    if type(obj) == "table" then
        model = obj.model
        scripts = obj.scripts
        obj = obj.obj
    else
        model = Entity(obj).state.model
        scripts = GetScriptsForModel(model)
    end


    if not scripts then
        developer(tag, "Model ^4"..tostring(model).."^0 has no scripts, ignoring call method "..method)
        return
    end

    for k,v in ipairs(scripts) do
        if not DoesEntityExist(obj) then       
            break
        end

        local instance = GetObjectScriptInstance(obj, v.name, true)
        
        if not instance then       
            break
        end
        
        if instance[method] then
            instance[method](instance, ...)
        end
        
              
        for hookMethod, hook in pairs(customHooks) do
                      
            if instance[hookMethod] and hook[method] then
                          
                local call = leap.registerfunc(function(...) 
                    CallMethodForAllObjectScripts(instance.obj, hookMethod, ...)
                end, {args={{name = "obj"},{name = "method"},},name="call",})

                hook[method](instance, call, ...)
            end
        end
    end
end, {args={},name="CallMethodForAllObjectScripts",})

  
RegisterObjectScript = leap.registerfunc(function(model, name, script)
    local hashmodel = type(model) == "string" and GetHashKey(model) or model

    if not modelScripts[hashmodel] then
        modelScripts[hashmodel] = {}
    end

    if not script then
        error("RegisterObjectScript: tried to register "..model.." > "..name.." but script is empty")
    end

    if IsObjectScriptRegistered(hashmodel, name) then
        developer(tag, "Model ^4"..model.."^0 > ^5"..name.."^0 is already registered, skipping")
        return
    end
    
    if name == "main" then
        table.insert(modelScripts[hashmodel], 1, {
            script = script,
            name = name
        })
    else
        table.insert(modelScripts[hashmodel], {
            script = script,
            name = name
        })
    end

    FlagModelIfUsesRegisterHooks(hashmodel, script)

          
    local scriptIndex = #modelScripts[hashmodel]

    if not table.empty(objectScripts) then
        for obj, scripts in pairs(objectScripts) do
            local model = GetEntityModel(obj)

                    
            if model == hashmodel and not objectScripts[obj][name] then
                objectScripts[obj][name] = CreateObjectScriptInstance(obj, scriptIndex, "Registered")
            end
        end
    end
end, {args={{name = "model"},{name = "name"},{name = "script"},},name="RegisterObjectScript",})

RegisterObjectsScript = leap.registerfunc(function(models, name, script)
    for k,v in pairs(models) do
        RegisterObjectScript(v, name, script)
    end
end, {args={{name = "models"},{name = "name"},{name = "script"},},name="RegisterObjectsScript",})

IsObjectScriptRegistered = leap.registerfunc(function(model, name)
    local hashmodel = type(model) == "string" and GetHashKey(model) or model

    return _IsObjectScriptRegistered(hashmodel, name)
end, {args={{name = "model"},{name = "name"},},name="IsObjectScriptRegistered",has_return=true,})

 
         
          
          
          

        
           
                             
RegisterCustomHook = leap.registerfunc(function(hookMethod, hookData)
    customHooks[hookMethod] = hookData
end, {args={{name = "hookMethod"},{name = "hookData"},},name="RegisterCustomHook",})

                   
               
  
     
GetExternalObjectScriptStatic = leap.registerfunc(function(model, name)
    if type(model) == "string" then
        model = GetHashKey(model)
    end
    
    if not modelScripts[model] then return end

    for k,v in pairs(modelScripts[model]) do
        if v.name == name then
            return v.script
        end
    end
end, {args={{name = "model"},{name = "name"},},name="GetExternalObjectScriptStatic",has_return=true,})

GetObjectScriptInstance = leap.registerfunc(function(obj, name, nocheck)
    if not obj then error("GetObjectScriptInstance: passed obj is nil, name: "..name) end
    
    if not nocheck then
        if not UtilityNet.GetUNetIdFromEntity(obj) then return end     

              
        local start = GetGameTimer()
        while not UtilityNet.IsEntityRendered(obj) do
            if GetGameTimer() - start > 5000 then
                error("GetObjectScriptInstance: UtilityNet.IsEntityRendered timed out for "..GetEntityArchetypeName(obj).." > "..name, 2)
            end
            Citizen.Wait(0)
        end
    end

    
    if not objectScripts[obj] then
        local model = GetEntityModel(obj)
              
        if _IsObjectScriptRegistered(model, name) then
                  
            local start = GetGameTimer()
            while not objectScripts[obj] or not objectScripts[obj][name] do
                if GetGameTimer() - start > 5000 then
                    error("GetObjectScriptInstance: timed out for "..GetEntityArchetypeName(obj).." > "..name, 2)
                end
                Citizen.Wait(0)
            end
        else               
            return nil 
        end
    end

    if not objectScripts[obj][name] then
        local model = GetEntityModel(obj)
        local scripts = GetScriptsForModel(model)
        local scriptIndex = nil

        for k,v in ipairs(scripts) do
            if v.name == name then
                scriptIndex = k
                break
            end
        end

        if not scriptIndex then
            return
        end

        CreateObjectScriptInstance(obj, scriptIndex, "GetInstance")
    end

    return objectScripts[obj][name]
end, {args={{name = "obj"},{name = "name"},{name = "nocheck"},},name="GetObjectScriptInstance",has_return=true,})

GetNetScriptInstance = leap.registerfunc(function(netid, name)
    if not netid then error("GetNetScriptInstance: passed netid is nil", 2) return end

    local start = GetGameTimer()
    while not UtilityNet.IsReady(netid) do
        if GetGameTimer() - start > 5000 then
            error("GetNetScriptInstance: timed out IsReady for netid "..tostring(netid), 2)
        end
        Citizen.Wait(0)
    end

    local obj = UtilityNet.GetEntityFromUNetId(netid)

    local start = GetGameTimer()
    while not UtilityNet.IsEntityRendered(obj) do
        if GetGameTimer() - start > 5000 then
            error("GetNetScriptInstance: timed out IsEntityRendered for netid "..tostring(netid)..", obj "..tostring(obj), 2)
        end
        Citizen.Wait(0)
    end

    local model = GetEntityModel(obj)
    if not IsObjectScriptRegistered(model, name) then
        return nil
    end

    local start = GetGameTimer()
    while not Entity(obj).state.om_scripts_created do
        if GetGameTimer() - start > 5000 then
            error("GetNetScriptInstance: timed out, not all scripts created after 5s for netid "..tostring(netid)..", obj "..tostring(obj), 2)
        end

        warn(obj..' waiting for all scripts to be created')
        Citizen.Wait(0)
    end

    return GetObjectScriptInstance(obj, name)
end, {args={{name = "netid"},{name = "name"},},name="GetNetScriptInstance",has_return=true,})

AreObjectScriptsFullyLoaded = leap.registerfunc(function(obj)
    if not DoesEntityExist(obj) then
        warn("AreObjectScriptsFullyLoaded: object "..tostring(obj).." doesn't exist, skipping")
        return false
    end

    local entity = Entity(obj)
    if entity and entity.state and entity.state.om_loaded then
        return true
    end

    return false
end, {args={{name = "obj"},},name="AreObjectScriptsFullyLoaded",has_return=true,})


RegisterCustomHook("OnStateChange", {
    OnSpawn = leap.registerfunc(function(env, call)
        env.changeHandler = UtilityNet.AddStateBagChangeHandler(env.id, leap.registerfunc(function(key, value)
            call(key, value)
        end, {args={{name = "key"},{name = "value"},},name="UtilityNet.AddStateBagChangeHandler",}))
    end, {args={},name="OnSpawn",}),
    OnDestroy = leap.registerfunc(function(env)
        UtilityNet.RemoveStateBagChangeHandler(env.changeHandler)
    end, {args={{name = "env"},},name="OnDestroy",})
})

if not UtilityNet then
    error("Please load the utility_lib before utility_objectify!")
end

local resource = GetCurrentResourceName()
UtilityNet.OnRender(function(id, obj, model)
    if UtilityNet.GetuNetIdCreator(id) ~= resource then
        return
    end

    if objectScripts[obj] then
        warn("Skipping render of "..id.." since it already has some registered scripts")
        return
    end

    if not registeredObjects[id] then
        CallOnRegister(id, model, GetEntityCoords(obj), GetEntityRotation(obj))
    else
        Citizen.Await(registeredObjects[id])
    end


    local model = GetEntityModel(obj)

    local objInfo = {
        obj = obj,
        netId = id,
        model = model,
        scripts = GetScriptsForModel(model)
    }

    local created = CreateObjectScriptsInstances(objInfo)

    if not created then
        return
    end

    Entity(obj).state:set("om_scripts_created", true, false)
    Entity(obj).state:set("model", model, false)             

    UtilityNet.PreserveEntity(id)

    CallMethodForAllObjectScripts(objInfo, "OnAwake")
    CallMethodForAllObjectScripts(objInfo, "OnSpawn")

    local main = GetObjectScriptInstance(obj, "main", true)

    if main and main.isAlive and not main:isAlive() then
        return
    end

    CallMethodForAllObjectScripts(objInfo, "AfterSpawn")
    
              
    if DoesEntityExist(obj) then
              
        Entity(obj).state:set("om_loaded", true, false)
    end
end)

UtilityNet.OnUnrender(function(id, obj, model)
    if not objectScripts[obj] then
        return
    end

    CallMethodForAllObjectScripts(obj, "OnDestroy")
    objectScripts[obj] = nil

    if Config?.ObjectManagementDebug?.Deleting then
        developer(tag, "Deleting ^4"..GetEntityArchetypeName(obj).."^0 instances")
    end

    DeleteEntity(obj)
end)

RegisterNetEvent("Utility:Net:EntityCreated", function(_, object)
    if registeredObjects[object.id] then
        return
    end

    rotation = object?.options?.rotation or vec3(0, 0, 0)
    CallOnRegister(object.id, object.model, object.coords, rotation)
end)

RegisterNetEvent("Utility:Net:RequestDeletion", function(uNetId, model, coords, rotation)
    rotation = rotation or vec3(0, 0, 0)

    registeredObjects[uNetId] = nil
    CreateTempObjectAndCallMethod(uNetId, model, "OnUnregister", coords, rotation)
    tempObjectsProperties[uNetId] = nil        
end)

Citizen.CreateThread(function()
    local entities = UtilityNet.GetServerEntities({
        where = {createdBy = resource},
        select = {"id", "model", "coords", "options"}
    })

    for _, entity in pairs(entities) do
        if not registeredObjects[entity.id] then
            CallOnRegister(entity.id, entity.model, entity.coords, entity.options.rotation)
        end
    end
end)

 
Citizen.CreateThread(function()
    if DevModeStatus then
        while true do
            local found, entity = GetEntityPlayerIsFreeAimingAt(PlayerId())

            if found and objectScripts[entity] then
                local coords = GetEntityCoords(entity)
                local text = "INSTANCES:"

                for name, instance in pairs(objectScripts[entity]) do
                    text = text .. "\n"..name.." : "..tostring(instance)
                end

                DrawText3Ds(coords, text)
            end
            
            Citizen.Wait(1)
        end
    end
end)




end


 
if IsDuplicityVersion() then
 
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
end, {args={{name = "id"},{name = "cid"},},name="findListeners",has_return=true,})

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
end, {args={{name = "id"},{name = "cid"},{name = "timeout"},},name="waitForListeners",has_return=true,})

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
                end, {args={{name = "_cid"},},name="call",has_return=true,})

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
        end, {args={},name="fn",has_return=true,})

        rawset(self, key, fn)  
        return fn
    end, {args={},name="__index",has_return=true,}),
    __newindex = leap.registerfunc(function(self, key, value)
        error("You can't register "..(IsServer and 'server' or 'client').." methods from the "..(IsServer and 'client' or 'server')..", please register them from the "..(IsServer and 'server' or 'client').." using the rpc decorator!")
    end, {args={{name = "self"},{name = "key"},{name = "value"},},name="__newindex",})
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
    end, {args={{name = "self"},{name = "key"},},name="__index",has_return=true,}),
    __newindex = leap.registerfunc(function(self, key, value)
        error("You can't register "..(IsServer and 'server' or 'client').." methods from the "..(IsServer and 'client' or 'server')..", please register them from the "..(IsServer and 'server' or 'client').." using the rpc decorator!")
    end, {args={{name = "self"},{name = "key"},{name = "value"},},name="__newindex",})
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
    end, {args={{name = "coords"},{name = "rotation"},{name = "options"},},name="constructor",}),

    deconstructor = leap.registerfunc(function(self)
        self:destroy()
    end, {args={},name="deconstructor",}),
    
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
    end, {args={},name="destroy",}),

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
            end, {args={{name = "listeners"},{name = "value"},{name = "initial"},},name="onStateChange",})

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
            end, {args={{name = "key"},{name = "value"},},name="UtilityNet.AddStateBagChangeHandler",}))
        end

        if self.plugins then
            for k,v in pairs(self.plugins) do
                v:init(id, state)
            end
        end
    end, {args={},name="init",}),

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
    end, {args={{name = "method"},},name="callOnAll",}),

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
    end, {args={{name = "coords"},{name = "rotation"},{name = "options"},},name="create",}),

    getCoords = leap.registerfunc(function(self)
        if self.id then
            return UtilityNet.GetEntityCoords(self.id)
        end
    end, {args={},name="getCoords",has_return=true,}),

    getCoordsOffset = leap.registerfunc(function(self, offset)
        local pos = self:getCoords()
        local rot = self:getRotation()

        return GetOffsetFromPositionInWorldCoords(pos, rot, offset)
    end, {args={{name = "offset"},},name="getCoordsOffset",has_return=true,}),

    setCoords = leap.registerfunc(function(self, coords)
        if self.id then
            UtilityNet.SetEntityCoords(self.id, coords)
        end
    end, {args={{name = "coords"},},name="setCoords",}),

    getRotation = leap.registerfunc(function(self)
        if self.id then
            return UtilityNet.GetEntityRotation(self.id) or vector3(0, 0, 0)
        end
    end, {args={},name="getRotation",has_return=true,}),

    setRotation = leap.registerfunc(function(self, rotation)
        if self.id then
            UtilityNet.SetEntityRotation(self.id, rotation)
        end
    end, {args={{name = "rotation"},},name="setRotation",}),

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
    end, {args={{name = "target"},{name = "bone"},{name = "pos"},{name = "rot"},{name = "options"},},name="attachTo",}),

    detach = leap.registerfunc(function(self)
        if self.id then
            UtilityNet.DetachEntity(self.id)
        end
    end, {args={},name="detach",}),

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
    end, {args={{name = "name"},{name = "child"},},name="addChild",}),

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
    end, {args={{name = "childOrName"},},name="removeChild",}),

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
    end, {args={{name = "path"},},name="getChild",has_return=true,}),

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
    end, {args={{name = "key"},{name = "value"},},name="getChildBy",has_return=true,}),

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
    end, {args={{name = "key"},{name = "value"},},name="getChildrenBy",has_return=true,})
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
    end, {args={{name = "coords"},{name = "rotation"},{name = "options"},},name="constructor",}),

    callOnAll = leap.registerfunc(function(self, ...)
        if not self.netId then
            return
        end

        BaseEntity.__prototype.callOnAll(self,...)
    end, {args={},name="callOnAll",}),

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
    end, {args={{name = "netId"},},name="_created",}),

    setCoords = leap.registerfunc(function(self, coords)
        if self.obj and DoesEntityExist(self.obj) then
            SetEntityCoords(self.obj, coords)
        end

        BaseEntity.__prototype.setCoords(self,coords)
    end, {args={{name = "coords"},},name="setCoords",}),

    setRotation = leap.registerfunc(function(self, rotation)
        if self.obj and DoesEntityExist(self.obj) then
            SetEntityRotation(self.obj, rotation.x, rotation.y, rotation.z, 2, true)
        end

        BaseEntity.__prototype.setRotation(self,rotation)
    end, {args={{name = "rotation"},},name="setRotation",}),

    detach = leap.registerfunc(function(self)
        BaseEntity.__prototype.detach(self)

        if self.netId then
            UtilityNet.AttachToNetId(self.id, self.netId, 0, vec3(0, 0, 0), vec3(0, 0, 0), false, false, 1, true)
        end
    end, {args={},name="detach",}),

    destroy = leap.registerfunc(function(self)
        BaseEntity.__prototype.destroy(self)
        self:destroyNetId()
    end, {args={},name="destroy",}),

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
    end, {args={},name="destroyNetId",}),

    _askPermission = leap.registerfunc(function(self)
        if not self.spawned then
            self.spawned = true
            return true
        end
        
        return false
    end, {args={},name="_askPermission",has_return=true,})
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
end, {args={{name = "uNetId"},{name = "__source"},},name="GetCallbacks",has_return=true,});GetCallbacks = rpc(GetCallbacks, true) or GetCallbacks;

GenerateCallbackId = leap.registerfunc(function()
    return "cb"..GetHashKey(tostring(math.random()) .. GetGameTimer())
end, {args={},name="GenerateCallbackId",has_return=true,})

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
        end, {args={{name = "_id"},{name = "data"},},name="Citizen.SetTimeout",}))
        p:resolve(data)
    end, {args={},name="AddEventHandler",}))

    return p
end, {args={},name="AwaitCallback",has_return=true,})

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
    end, {args={{name = "cid"},},name="__index",has_return=true,})
})

Client = setmetatable({
    DisableTimeoutForNext = leap.registerfunc(function()
        disableTimeoutNext = true
    end, {args={},name="DisableTimeoutForNext",})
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
    end, {args={{name = "cid"},},name="__index",has_return=true,}),
})



end