#!/usr/bin/env python3
"""
Headless Lua 5.1 syntax validator and LuaUnit test runner for Skynet-IADS.
Uses lupa.lua51 (exact DCS World Lua 5.1 VM) to:
  1. Syntax-check every .lua file under skynet-iads-source/ and demo-missions/skynet-iads-compiled.lua.
  2. Load demo-missions/skynet-iads-compiled.lua inside a realistic DCS API mock environment.
  3. Execute unit-tests/test-skynet-iads-harm-detection.lua and unit-tests/test-wp8a-modernization.lua
     with unit-tests/luaunit.lua.
"""

from __future__ import annotations

import pathlib
import sys
from lupa.lua51 import LuaRuntime

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC_DIR = REPO_ROOT / "skynet-iads-source"
COMPILED_SCRIPT = REPO_ROOT / "demo-missions" / "skynet-iads-compiled.lua"
UNIT_TESTS_DIR = REPO_ROOT / "unit-tests"


DCS_MOCK_LUA = r"""
-- Minimal, realistic DCS World 2.9 + MIST API mock for headless Lua 5.1 unit tests
env = {
    info = function(msg)
        if _SHOW_ENV_INFO then
            print(tostring(msg))
        end
    end,
    warning = function(msg) print("[WARN] " .. tostring(msg)) end,
    error = function(msg) print("[ERR] " .. tostring(msg)) end,
}

trigger = {
    action = {
        outText = function(msg, duration) end,
        explosion = function(point, power) end,
    },
}

coalition = {
    side = {
        NEUTRAL = 0,
        RED = 1,
        BLUE = 2,
    },
}

Object = {
    Category = {
        UNIT = 1,
        WEAPON = 2,
        STATIC = 3,
        BASE = 4,
        SCENERY = 5,
        CARGO = 6,
    },
}

Unit = {
    Category = {
        AIRPLANE = 0,
        HELICOPTER = 1,
        GROUND_UNIT = 2,
        SHIP = 3,
        STRUCTURE = 4,
    },
    SensorType = {
        OPTIC = 0,
        RADAR = 1,
        IRST = 2,
        RWR = 3,
    },
}
Unit.__index = Unit

Group = {
    Category = {
        AIRPLANE = 0,
        HELICOPTER = 1,
        GROUND = 2,
        SHIP = 3,
        TRAIN = 4,
    },
}
Group.__index = Group

StaticObject = {}
StaticObject.__index = StaticObject

Weapon = {
    Category = {
        SHELL = 0,
        MISSILE = 1,
        ROCKET = 2,
        BOMB = 3,
    },
    GuidanceType = {
        INS = 1,
        IR = 2,
        RADAR_ACTIVE = 3,
        RADAR_SEMI_ACTIVE = 4,
        RADAR_PASSIVE = 5,
        TV = 6,
        LASER = 7,
        TELE = 8,
    },
    MissileCategory = {
        AAM = 1,
        SAM = 2,
        BM = 3,
        ANTI_SHIP = 4,
        CRUISE = 5,
        OTHER = 6,
    },
}

Controller = {
    Detection = {
        VISUAL = 1,
        OPTIC = 2,
        RADAR = 4,
        IRST = 8,
        RWR = 16,
        DLINK = 32,
    },
}

AI = {
    Option = {
        Air = {
            id = { ROE = 0 },
            val = {
                ROE = {
                    WEAPON_FREE = 0,
                    OPEN_FIRE_WEAPON_FREE = 1,
                    OPEN_FIRE = 2,
                    RETURN_FIRE = 3,
                    WEAPON_HOLD = 4,
                },
            },
        },
        Ground = {
            id = {
                ROE = 0,
                ALARM_STATE = 9,
                ENGAGE_AIR_WEAPONS = 20,
                EVASION_OF_ARM = 31,
            },
            val = {
                ROE = {
                    OPEN_FIRE = 2,
                    RETURN_FIRE = 3,
                    WEAPON_HOLD = 4,
                },
                ALARM_STATE = {
                    AUTO = 0,
                    GREEN = 1,
                    RED = 2,
                },
            },
        },
        Naval = {
            id = { ROE = 0 },
            val = {
                ROE = {
                    OPEN_FIRE = 2,
                    RETURN_FIRE = 3,
                    WEAPON_HOLD = 4,
                },
            },
        },
    },
}

world = {
    event = {
        S_EVENT_SHOT = 1,
        S_EVENT_DEAD = 8,
        S_EVENT_BIRTH = 15,
        S_EVENT_SHOOTING_START = 23,
        S_EVENT_SHOOTING_END = 24,
    },
    _handlers = {},
    addEventHandler = function(handler)
        table.insert(world._handlers, handler)
    end,
    removeEventHandler = function(handler)
        for i = #world._handlers, 1, -1 do
            if world._handlers[i] == handler then
                table.remove(world._handlers, i)
            end
        end
    end,
}

timer = {
    _time = 1000,
    _absTime = 43200,
    getTime = function() return timer._time end,
    getAbsTime = function() return timer._absTime end,
    getTime0 = function() return 43200 end,
}

land = {
    SurfaceType = { LAND = 1, SHALLOW_WATER = 2, WATER = 3, ROAD = 4, RUNWAY = 5 },
    getSurfaceType = function(vec2) return 1 end,
    getHeight = function(vec2) return 0 end,
    getClosestPointOnRoads = function(roadType, x, y) return x, y end,
    getIP = function(origin, dir, dist) return origin end,
}

missionCommands = {
    addSubMenu = function(name) return { name = name } end,
    addCommand = function(name, path, fn, arg) return { name = name } end,
    removeItem = function(item) end,
}

local _nextTaskId = 1
mist = {
    DBs = {
        unitsByName = {},
        groupsByName = {},
        zonesByName = {},
    },
    _scheduled = {},
    scheduleFunction = function(fn, args, startTime, rep)
        local id = _nextTaskId
        _nextTaskId = _nextTaskId + 1
        mist._scheduled[id] = { id = id, fn = fn, args = args, startTime = startTime, rep = rep }
        return id
    end,
    removeFunction = function(id)
        if id ~= nil then
            mist._scheduled[id] = nil
        end
    end,
    random = function(a, b) return math.random(a, b) end,
    getHeading = function(unit)
        local pos = unit:getPosition()
        local heading = math.atan2(pos.x.z, pos.x.x)
        if heading < 0 then
            heading = heading + 2 * math.pi
        end
        return heading
    end,
    getLeadPos = function(grp)
        local units = grp:getUnits()
        if units and units[1] then
            return units[1]:getPosition().p
        end
        return { x = 0, y = 0, z = 0 }
    end,
    groupToRandomZone = function() end,
    getRandPointInCircle = function(p) return { x = p.x, y = p.z } end,
    terrainHeightDiff = function() return 0 end,
    utils = {
        round = function(num, idp)
            local mult = 10 ^ (idp or 0)
            return math.floor(num * mult + 0.5) / mult
        end,
        toDegree = function(angleRad)
            return angleRad * 180 / math.pi
        end,
        metersToNM = function(meters)
            return meters / 1852
        end,
        metersToFeet = function(meters)
            return meters * 3.28084
        end,
        get2DDist = function(p1, p2)
            local dx = (p1.x or 0) - (p2.x or 0)
            local dz = (p1.z or 0) - (p2.z or 0)
            return math.sqrt(dx * dx + dz * dz)
        end,
        get3DDist = function(p1, p2)
            local dx = (p1.x or 0) - (p2.x or 0)
            local dy = (p1.y or 0) - (p2.y or 0)
            local dz = (p1.z or 0) - (p2.z or 0)
            return math.sqrt(dx * dx + dy * dy + dz * dz)
        end,
        getHeadingPoints = function(p1, p2)
            local dx = (p2.x or 0) - (p1.x or 0)
            local dz = (p2.z or 0) - (p1.z or 0)
            local heading = math.atan2(dz, dx)
            if heading < 0 then
                heading = heading + 2 * math.pi
            end
            return heading
        end,
    },
}

DCSMock = {
    units = {},
    groups = {},
    statics = {},
}

function DCSMock.reset()
    DCSMock.units = {}
    DCSMock.groups = {}
    DCSMock.statics = {}
    mist.DBs.unitsByName = {}
    mist.DBs.groupsByName = {}
    mist._scheduled = {}
    world._handlers = {}
    timer._time = 1000
    timer._absTime = 43200
    _G.JammedLaunchers = {}
    _G.SkynetDarkGroups = {}
end

function DCSMock.dispatchEvent(event)
    local snapshot = {}
    for i = 1, #world._handlers do
        snapshot[i] = world._handlers[i]
    end
    for i = 1, #snapshot do
        if snapshot[i] and snapshot[i].onEvent then
            snapshot[i]:onEvent(event)
        end
    end
end

function DCSMock.registerUnit(unit)
    DCSMock.units[unit:getName()] = unit
    mist.DBs.unitsByName[unit:getName()] = unit
end

function DCSMock.registerGroup(group)
    DCSMock.groups[group:getName()] = group
    mist.DBs.groupsByName[group:getName()] = group
    local units = group:getUnits()
    if units then
        for i = 1, #units do
            DCSMock.registerUnit(units[i])
        end
    end
end

function Unit.getByName(name)
    return DCSMock.units[name]
end

function Group.getByName(name)
    return DCSMock.groups[name]
end

function StaticObject.getByName(name)
    return DCSMock.statics[name]
end
"""


def syntax_check_all(lua: LuaRuntime) -> int:
    files = sorted(SRC_DIR.rglob("*.lua"))
    files.append(COMPILED_SCRIPT)
    files.append(UNIT_TESTS_DIR / "test-wp8a-modernization.lua")
    files.append(UNIT_TESTS_DIR / "test-wp8b-dcs29-perf-somon.lua")
    files.append(UNIT_TESTS_DIR / "test-wp2b-mixed-pd-and-db.lua")

    check_fn = lua.eval(
        """
        function(src, name)
            local chunk, err = loadstring(src, name)
            if chunk == nil then
                return false, tostring(err)
            end
            return true, ""
        end
        """
    )
    checked = 0
    errors = []
    for path in files:
        content = path.read_text(encoding="utf-8-sig")
        ok, err = check_fn(content, f"@{path.relative_to(REPO_ROOT)}")
        if not ok:
            errors.append((path, err))
        else:
            checked += 1
    if errors:
        for path, err in errors:
            print(f"[SYNTAX ERROR] {path}: {err}", file=sys.stderr)
        raise SystemExit(1)
    print(f"[OK] Lua 5.1 syntax verified on {checked} files (including compiled script).")
    return checked


def run_luaunit_tests(lua: LuaRuntime) -> int:
    lua.execute(DCS_MOCK_LUA)
    lua.execute(COMPILED_SCRIPT.read_text(encoding="utf-8-sig"))

    # Load luaunit.lua (sets global `lu`)
    luaunit_src = (UNIT_TESTS_DIR / "luaunit.lua").read_text(encoding="utf-8-sig")
    lua.execute(luaunit_src)

    # Load pure-logic existing suite + new WP-8A modernization suite
    test_files = [
        UNIT_TESTS_DIR / "test-skynet-iads-harm-detection.lua",
        UNIT_TESTS_DIR / "test-wp8a-modernization.lua",
        UNIT_TESTS_DIR / "test-wp8b-dcs29-perf-somon.lua",
        UNIT_TESTS_DIR / "test-wp2b-mixed-pd-and-db.lua",
    ]
    for tf in test_files:
        lua.execute(tf.read_text(encoding="utf-8-sig"))

    runner = lua.eval(
        """
        function()
            _SHOW_ENV_INFO = true
            local runner = lu.LuaUnit.new()
            runner:setOutputType("text")
            local failures = runner:runSuite()
            _SHOW_ENV_INFO = false
            return failures, runner.result.selectedCount, runner.result.successCount
        end
        """
    )
    failures, total, passed = runner()
    print(f"[SUMMARY] LuaUnit: {passed}/{total} passed, {failures} failures.")
    return int(failures)


def main() -> None:
    lua = LuaRuntime(unpack_returned_tuples=True)
    syntax_check_all(lua)
    failures = run_luaunit_tests(lua)
    if failures != 0:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
