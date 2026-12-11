local Script = {}

-- ==================== 属性面板配置 ====================
Script.propertys = {
    varPlayerVarId = { 
        type = Mini.String, 
        displayName = "云变量ID", 
        sort = 1 
    },
    varBcastSet = { 
        type = Mini.String, 
        displayName = "存入/修改广播", 
        sort = 2 
    },
    varBcastDel = { 
        type = Mini.String, 
        displayName = "删除广播", 
        sort = 3 
    },
    varBcastGet = { 
        type = Mini.String, 
        displayName = "查询广播", 
        sort = 4 
    },
    varBcastResult = { 
        type = Mini.String, 
        displayName = "查询结果返回广播", 
        sort = 5 
    }
}

local PLAYER_VAR_ID
local BCAST_SET, BCAST_DEL, BCAST_GET, BCAST_RESULT

-- ==================== 编解码 ====================
local function encode(tbl)
    local parts = {}
    for k, v in pairs(tbl) do
        table.insert(parts, tostring(k) .. "=" .. tostring(v))
    end
    return table.concat(parts, ";")
end

local function decode(str)
    local tbl = {}
    if not str or str == "" then return tbl end
    for kv in string.gmatch(str, "([^;]+)") do
        local k, v = string.match(kv, "^([^=]+)=(.*)$")
        if k and v then
            if v == "true" then tbl[k] = true
            elseif v == "false" then tbl[k] = false
            else tbl[k] = tonumber(v) or v end
        end
    end
    return tbl
end

-- ==================== 核心接口 ====================
function SetPlayerData(playerid, key, value)
    local strData = Data:GetValue(PLAYER_VAR_ID, playerid)
    local tbl = decode(strData)
    tbl[key] = value
    Data:SetValue(PLAYER_VAR_ID, playerid, encode(tbl))
end

function DelPlayerData(playerid, key)
    local strData = Data:GetValue(PLAYER_VAR_ID, playerid)
    local tbl = decode(strData)
    if tbl[key] ~= nil then
        tbl[key] = nil
        Data:SetValue(PLAYER_VAR_ID, playerid, encode(tbl))
    end
end

function GetPlayerData(playerid, key)
    local strData = Data:GetValue(PLAYER_VAR_ID, playerid)
    local tbl = decode(strData)
    return tbl[key]
end

function Script:OnStart()
    PLAYER_VAR_ID = self.varPlayerVarId
    BCAST_SET = self.varBcastSet
    BCAST_DEL = self.varBcastDel
    BCAST_GET = self.varBcastGet
    BCAST_RESULT = self.varBcastResult

    -- 注册存入广播
    self:AddCustomEvent(BCAST_SET, function(event, a1, a2, a3)
        local playerid = tonumber(a1 or event.arg1)
        local key = tostring(a2 or event.arg2)
        local raw_val = a3 or event.arg3

        if not playerid or not key or key == "nil" or string.find(key, "[;=]") then return end
        SetPlayerData(playerid, key, raw_val)
    end)

    -- 注册删除广播
    self:AddCustomEvent(BCAST_DEL, function(event, a1, a2)
        local playerid = tonumber(a1 or event.arg1)
        local key = tostring(a2 or event.arg2)

        if not playerid or not key or key == "nil" or string.find(key, "[;=]") then return end
        DelPlayerData(playerid, key)
    end)

    -- 注册查询广播
    self:AddCustomEvent(BCAST_GET, function(event, a1, a2, a3)
        local playerid = tonumber(a1 or event.arg1)
        local key = tostring(a2 or event.arg2)
        local out_type = tonumber(a3 or event.arg3) or 1

        if not playerid or not key or key == "nil" or string.find(key, "[;=]") then return end

        local val = GetPlayerData(playerid, key)
        local result_val
        
        if out_type == 1 then
            result_val = tonumber(val) or 0
        else
            result_val = tostring(val or "")
        end
        
        self:PushCustomEvent(BCAST_RESULT, playerid, key, result_val)
    end)
end

return Script