
package;

import openfl.Lib;
import openfl.events.UncaughtErrorEvent;
import openfl.events.ErrorEvent;
import openfl.errors.Error;

import haxe.CallStack;
import haxe.CallStack.StackItem;

class ErrorHandler
{
    public static var crashed:Bool = false;

    public static function init():Void
    {
        Lib.current.loaderInfo.uncaughtErrorEvents.addEventListener(
            UncaughtErrorEvent.UNCAUGHT_ERROR,
            onError
        );

        untyped __global__.__hxcpp_set_critical_error_handler(
            onCriticalError
        );
    }

    static function onError(e:UncaughtErrorEvent):Void
    {
        if (crashed) return;

        crashed = true;

        try
        {
            e.preventDefault();
            e.stopPropagation();
            e.stopImmediatePropagation();
        }
        catch (_:Dynamic) {}

        handleCrash(e.error);
    }

    static function onCriticalError(message:Dynamic):Void
    {
        if (crashed) return;

        crashed = true;
        handleCrash(message);
    }

    static function handleCrash(error:Dynamic):Void
    {
        var errorMessage:String = "";

        if (Std.isOfType(error, Error))
            errorMessage = cast(error, Error).message;
        else if (Std.isOfType(error, ErrorEvent))
            errorMessage = cast(error, ErrorEvent).text;
        else
            errorMessage = Std.string(error);

        var stack = CallStack.exceptionStack(true);
        var stackText = "";

        for (item in stack)
        {
            switch (item)
            {
                case FilePos(_, file, line, _):
                    stackText += file + " (line " + line + ")\n";

                case Method(cls, func):
                    stackText += cls + "." + func + "()\n";

                default:
            }
        }

        var crashText =
            "Uncaught Error:(!\n\n" +
            errorMessage +
            "\n\nSTACK TRACE:\n" +
            stackText;

        trace(crashText);

        #if sys
        Sys.println(crashText);
        #end

        #if cpp
        Sys.exit(1);
        #end
    }

    public static function onShaderError(
        shaderName:String,
        error:Dynamic
    ):Void
    {
        shaderCrash(shaderName, error);
    }

    public static function shaderCrash(
        shaderName:String,
        error:Dynamic
    ):Void
    {
        if (crashed) return;

        crashed = true;

        var crashText =
            "[SHADER COMPILATION ERROR]\n\n" +
            "Shader: " + shaderName +
            "\n\nError:\n" + Std.string(error) +
            "\n\nSTACK TRACE:\n" +
            CallStack.toString(CallStack.callStack());

        trace(crashText);

        #if sys
        Sys.println(crashText);
        #end

        #if cpp
        Sys.exit(1);
        #end
    }
}
