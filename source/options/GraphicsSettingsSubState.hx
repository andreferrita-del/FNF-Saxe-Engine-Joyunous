
package options;

import flixel.FlxG;
import flixel.FlxSprite;

class GraphicsSettingsSubState extends BaseOptionsMenu
{
    public function new()
    {
        var options:Array<Option> = [];

        options.push(new Option("Low Quality", "Disables some visual details to improve performance.", "lowQuality", "bool", false));

        var antialiasing = new Option("Anti-Aliasing", "Enables smoother image rendering.", "globalAntialiasing", "bool", true);
        antialiasing.onChange = onChangeAntiAliasing;
        options.push(antialiasing);

        options.push(new Option("Shaders", "Enables or disables shader effects.", "shaders", "bool", true));

        var fps = new Option("Framerate", "Changes the game's update and drawing frame rate.", "framerate", "int", 60);
        fps.minValue = 30;
        fps.maxValue = 240;
        fps.changeValue = 10;
        fps.displayFormat = "%v FPS";
        fps.onChange = onChangeFramerate;
        options.push(fps);

        super("Graphics", options);
    }

    function onChangeAntiAliasing():Void
    {
        var enabled:Bool = optionsArray[1].getValue() == true;

        for (member in members)
        {
            if (Std.isOfType(member, FlxSprite))
            {
                var sprite:FlxSprite = cast member;
                sprite.antialiasing = enabled;
            }
        }
    }

    function onChangeFramerate():Void
    {
        var fps:Int = Std.int(optionsArray[3].getValue());

        FlxG.updateFramerate = fps;
        FlxG.drawFramerate = fps;
    }
}
