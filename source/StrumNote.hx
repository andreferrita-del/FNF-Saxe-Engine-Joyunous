
package;

import flixel.FlxSprite;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.FlxG;

class StrumNote extends FlxSprite
{
    public var resetAnim:Float = 0;
    public var noteData:Int = 0;
    public var direction:Float = 90;
    public var downScroll:Bool = false;
    public var sustainReduce:Bool = true;
    public var player:Int = 0;

    public var texture:String = "NOTE_assets";

    public var colors:Array<Int> = [
        0xFFC24B99,
        0xFF00FFFF,
        0xFF12FA05,
        0xFFFF0000
    ];

    public function new(
        x:Float,
        y:Float,
        leData:Int,
        player:Int = 0
    )
    {
        super(x, y);

        noteData = leData;
        this.player = player;

        if (noteData < 0 || noteData > 3)
            noteData = 0;

        scrollFactor.set();

        reloadNote();
        playAnim("static");

        ID = noteData;
    }

    public function reloadNote():Void
    {
        var lastAnim:String = null;

        if (animation.curAnim != null)
            lastAnim = animation.curAnim.name;

        var atlasLoaded = false;

        try
        {
            frames = FlxAtlasFrames.fromSparrow(
                "assets/images/" + texture + ".png",
                "assets/images/" + texture + ".xml"
            );

            loadAnimations();
            atlasLoaded = true;
        }
        catch (e:Dynamic)
        {
            atlasLoaded = false;
        }

        if (!atlasLoaded)
        {
            makeGraphic(112, 112, colors[noteData]);

            animation.add("static", [0]);
            animation.add("pressed", [0]);
            animation.add("confirm", [0]);
        }

        setGraphicSize(Std.int(width * 0.7));
        updateHitbox();

        if (lastAnim != null)
            playAnim(lastAnim, true);
    }

    function loadAnimations():Void
    {
        animation.addByPrefix("green", "arrowUP");
        animation.addByPrefix("blue", "arrowDOWN");
        animation.addByPrefix("purple", "arrowLEFT");
        animation.addByPrefix("red", "arrowRIGHT");

        switch (noteData)
        {
            case 0:
                animation.addByPrefix("static", "arrowLEFT");
                animation.addByPrefix("pressed", "left press", 24, false);
                animation.addByPrefix("confirm", "left confirm", 24, false);

            case 1:
                animation.addByPrefix("static", "arrowDOWN");
                animation.addByPrefix("pressed", "down press", 24, false);
                animation.addByPrefix("confirm", "down confirm", 24, false);

            case 2:
                animation.addByPrefix("static", "arrowUP");
                animation.addByPrefix("pressed", "up press", 24, false);
                animation.addByPrefix("confirm", "up confirm", 24, false);

            case 3:
                animation.addByPrefix("static", "arrowRIGHT");
                animation.addByPrefix("pressed", "right press", 24, false);
                animation.addByPrefix("confirm", "right confirm", 24, false);
        }
    }

    public function postAddedToGroup():Void
    {
        x += Note.swagWidth * noteData;
        x += 50;
        x += (FlxG.width / 2) * player;

        ID = noteData;

        playAnim("static");
    }

    public function playAnim(anim:String, ?force:Bool = false):Void
    {
        animation.play(anim, force);

        centerOffsets();
        centerOrigin();
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (resetAnim > 0)
        {
            resetAnim -= elapsed;

            if (resetAnim <= 0)
            {
                playAnim("static");
                resetAnim = 0;
            }
        }

        if (
            animation.curAnim != null
            && animation.curAnim.name == "confirm"
        )
        {
            centerOrigin();
        }
    }
}
