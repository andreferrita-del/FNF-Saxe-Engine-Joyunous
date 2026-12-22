
package scripting;

import haxe.io.Path;
import openfl.utils.Assets;
//import states.PlayState;

#if sys
import sys.FileSystem;
import sys.io.File;
#end

class SXCManager
{
    public var interpreter:SXCInterpreter;
    public var lastError:String = "";
    public var loadedScripts:Array<String> = [];

    public function new()
    {
        interpreter = new SXCInterpreter();
    }

    public function installGameplayAPI(playState:PlayState):Void
    {
        SXCGameAPI.install(interpreter, playState);
    }

    public function executeString(source:String):Bool
    {
        lastError = "";

        try
        {
            var lexer = new SXCLexer(source);
            var tokens = lexer.scanTokens();
            var parser = new SXCParser(tokens);
            var statements = parser.parse();

            interpreter.interpret(statements);
            return true;
        }
        catch (error:Dynamic)
        {
            lastError = Std.string(error);
            trace("SXC Runtime Error: " + lastError);
            return false;
        }
    }

    
public function executeFile(path:String):Bool
{
    try
    {
        var source:String = null;

        // First try packaged OpenFL assets.
        if (Assets.exists(path))
        {
            source = Assets.getText(path);
        }

        // Then try the regular filesystem.
        #if sys
        else if (FileSystem.exists(path) && !FileSystem.isDirectory(path))
        {
            source = File.getContent(path);
        }
        #end

        if (source == null)
        {
            trace("SXC: Script not found: " + path);
            return false;
        }

        executeString(source);
        loadedScripts.push(path);

        trace("SXC: Loaded " + path);
        return true;
    }
    catch (e:Dynamic)
    {
        lastError = Std.string(e);
        trace("SXC File Error [" + path + "]: " + lastError);
        return false;
    }
}

public function executeDirectory(directory:String):Int
{
    var scripts:Array<String> = [];

    var normalized:String = directory;
    if (!StringTools.endsWith(normalized, "/"))
        normalized += "/";

    // Search scripts included in the compiled assets.
    try
    {
        for (assetPath in Assets.list())
        {
            if (!StringTools.startsWith(assetPath, normalized))
                continue;

            var relative:String = assetPath.substr(normalized.length);

            // Only direct children of this directory.
            if (relative.indexOf("/") >= 0)
                continue;

            if (StringTools.endsWith(relative.toLowerCase(), ".sxc"))
                scripts.push(assetPath);
        }
    }
    catch (e:Dynamic)
    {
        trace("SXC: Could not list packaged assets.");
    }

    // Search loose files on desktop or accessible filesystem.
    #if sys
    if (FileSystem.exists(directory) && FileSystem.isDirectory(directory))
    {
        for (file in FileSystem.readDirectory(directory))
        {
            var fullPath = normalized + file;

            if (FileSystem.isDirectory(fullPath))
                continue;

            if (!StringTools.endsWith(file.toLowerCase(), ".sxc"))
                continue;

            if (scripts.indexOf(fullPath) == -1)
                scripts.push(fullPath);
        }
    }
    #end

    scripts.sort(function(a:String, b:String):Int
    {
        return Reflect.compare(
            Path.withoutDirectory(a).toLowerCase(),
            Path.withoutDirectory(b).toLowerCase()
        );
    });

    var loaded:Int = 0;

    for (script in scripts)
    {
        if (executeFile(script))
            loaded++;
    }

    trace("SXC: " + loaded + " scripts loaded from " + directory);

    return loaded;
}

public function executeSongScripts(songName:String):Int
{
    if (songName == null || songName.length == 0)
        return 0;

    var folderName:String = Song.formatToSongPath(songName);
    var directory:String = "assets/data/scripts/" + folderName;

    return executeDirectory(directory);
}

    public function call(
    name:String,
    args:Array<SXCValue> = null
):SXCValue
{
    if (args == null)
        args = [];

    if (!interpreter.environment.exists(name))
        return SXCValue.VNull;

    try
    {
        return interpreter.callGlobal(name, args);
    }
    catch (e:Dynamic)
    {
        lastError = Std.string(e);
        trace("SXC Callback Error [" + name + "]: " + lastError);
        return SXCValue.VNull;
    }
}

    public function getVariable(name:String):SXCValue
    {
        return interpreter.environment.get(name);
    }

    public function setVariable(name:String, value:SXCValue):Void
    {
        if (interpreter.environment.exists(name))
            interpreter.environment.assign(name, value);
        else
            interpreter.environment.define(name, value);
    }

    public function reset():Void
    {
        interpreter = new SXCInterpreter();
        loadedScripts = [];
        lastError = "";
    }
}
