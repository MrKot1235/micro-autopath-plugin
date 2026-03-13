VERSION = "1.0.0"


local config = import("micro/config")
local buffer = import("micro/buffer")


function autopath(view)
	local buf = view.Buf
    local cursor = buf:GetActiveCursor()

    local line = buf:Line(cursor.Loc.Y)
    local before = string.sub(line, 1, cursor.Loc.X)
    
    local pathPrefix = string.match(before, "[%a%d%._/-~]+$")
    if not pathPrefix then
    	return
   	end
   	
   	local home = os.getenv("HOME")
   	if string.sub(pathPrefix, 1, 1) == "~" then
   	    pathPrefix = string.gsub(pathPrefix, "^~", home)
   	end
   	
	local dirPrefix = string.match(pathPrefix, "(.*/)")

	if string.sub(pathPrefix, -1) == "/" then
		local cmd = string.format("ls -la -1 %s | wc -l", pathPrefix)
		local handle = io.popen(cmd)
        local output = handle:read("*a")
        handle:close()

        if string.sub(output, 1, 1) == "4" then
        	local cmd = string.format("find %s -maxdepth 1 -mindepth 1 -wholename '%s*' | head -n 1 2>/dev/null", dirPrefix, pathPrefix)
   	        local handle = io.popen(cmd)
   	        local match = handle:read("*a")
   	        handle:close()
   	        
   	        if match == "" then return end

			local completion = string.sub(match, #pathPrefix + 1, -2)
            local loc = buffer.Loc(cursor.Loc.X, cursor.Loc.Y)
            buf:Insert(loc, completion)
  	    end
    elseif (string.find(pathPrefix, "/") or string.find(pathPrefix, "%.")) then
        local cmd = string.format("find %s -maxdepth 1 -wholename '%s*' | head -n 1 2>/dev/null", dirPrefix, pathPrefix)
        local handle = io.popen(cmd)
        local output = handle:read("*a")
        handle:close()
       
        if output ~= "" then
            local match = string.match(output, "[^\n]+")
            if match then

				local checkCmd = string.format("[ -d '%s' ] && echo 'true'", match)
			    local checkHandle = io.popen(checkCmd)
			    local isDir = checkHandle:read("*l")
			    checkHandle:close()
			    if isDir == "true" and string.sub(match, -1) ~= "/" then
		            match = match .. "/"
		        end

                local completion = string.sub(match, #pathPrefix + 1)
                local loc = buffer.Loc(cursor.Loc.X, cursor.Loc.Y)
                buf:Insert(loc, completion)
            end
        end
	end	
end


function init()
	config.MakeCommand("autopath", autopath, config.NoComplete)
    config.TryBindKey("Ctrl-w", "lua:autopath.autopath", false)
    -- config.AddRuntimeFile("autoPath", config.RTHelp, "help/join-lines-plugin.md")
end
