package states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import backend.EngineConfig;

class PlaceholderState extends FlxState
{
    var section:String;

    public function new(section:String)
    {
        super();
        this.section = section;
    }

    override public function create():Void
    {
        super.create();

        FlxG.camera.bgColor = FlxColor.fromRGB(13, 13, 23);

        var title = new FlxText(
            0, 260, EngineConfig.WIDTH,
            section, 48
        );

        title.setFormat(
            null, 48,
            FlxColor.fromRGB(0, 240, 205),
            CENTER
        );

        add(title);

        var description = new FlxText(
            0, 335, EngineConfig.WIDTH,
            "COMING IN A FUTURE VERSION", 20
        );

        description.setFormat(null, 20, FlxColor.WHITE, CENTER);
        add(description);

        var back = new FlxText(
            0, 620, EngineConfig.WIDTH,
            "PRESS ESC OR TAP HERE TO RETURN", 18
        );

        back.setFormat(null, 18, FlxColor.GRAY, CENTER);
        add(back);
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (FlxG.keys.justPressed.ESCAPE ||
            (FlxG.mouse.justPressed && FlxG.mouse.y > 580))
        {
            FlxG.switchState(() -> new MainMenuState());
        }
    }
}
