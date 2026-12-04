package.path = '/tool/lualib/?.lua;/tool/lualib/nelua/thirdparty/?.lua;' .. package.path

local fs = require 'nelua.utils.fs'
fs.findnelualib = function() return '/tool/lib', '/tool/lualib' end
fs.findluabin = function() return '/nelua-lua' end
fs.findcc = function() return 'clang' end

local ccinfo = dofile('/tool/ccinfo.lua')
local compiler = require 'nelua.ccompiler'
compiler.get_cc_info = function() return ccinfo end
compiler.compile_code = function(code, path) assert(fs.makefile(path, code)) end

local config = require 'nelua.configer'.get_default()
config.cache_dir = '/cache'
config.path = './?.nelua;./?/init.nelua;/tool/lib/?.nelua;/tool/lib/?/init.nelua'
local function unavailable() return nil, 'Processes are unavailable in the browser' end
io.popen, os.execute = unavailable, unavailable

local runner = require 'nelua.runner'
if arg[1] == 'header' then
  local output <close> = assert(io.open('/generated.h', 'w'))
  io.stdout = output
  local status = runner.run({'--print-c-header', '--no-color', 'program.nelua'})
  output:flush()
  os.exit(status)
end
os.exit(runner.run({'-c', '--no-color', '--no-cache', '-o', '/generated.c', 'program.nelua'}))
