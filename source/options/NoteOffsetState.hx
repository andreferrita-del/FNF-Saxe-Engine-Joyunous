
package options;

using StringTools;

import flixel.FlxG;
import flixel.FlxState;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;
import flixel.util.FlxColor;
import flixel.group.FlxSpriteGroup;

class NoteOffsetState extends FlxState
{
    static var comboOffset:Array<Int> = [0, 0, 0, 0];
    static var noteOffset:Int = 0;

    var rating:FlxText;
    var combo:FlxText;
    var info:FlxText;
    var modeText:FlxText;
    var delayText:FlxText;

    var comboMode:Bool = true;
    var selectedOffset:Int = 0;
    var holdTime:Float = 0;

    override public function create():Void
    {
        super.create();

        FlxG.sound.pause();

        var background = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF20202A);
        add(background);

        var title = new FlxText(0, 25, FlxG.width, "NOTE OFFSET", 32);
        title.setFormat(null, 32, FlxColor.WHITE, FlxTextAlign.CENTER);
        add(title);

        modeText = new FlxText(0, 90, FlxG.width, "", 22);
        modeText.setFormat(null, 22, FlxColor.WHITE, FlxTextAlign.CENTER);
        add(modeText);

        rating = new FlxText(0, 230, FlxG.width, "SICK!", 42);
        rating.setFormat(null, 42, FlxColor.CYAN, FlxTextAlign.CENTER);
        add(rating);

        combo = new FlxText(0, 310, FlxG.width, "012", 48);
        combo.setFormat(null, 48, FlxColor.WHITE, FlxTextAlign.CENTER);
        add(combo);

        info = new FlxText(20, 430, FlxG.width - 40, "", 20);
        info.setFormat(null, 20, FlxColor.WHITE, FlxTextAlign.CENTER);
        add(info);

        delayText = new FlxText(20, 490, FlxG.width - 40, "", 24);
        delayText.setFormat(null, 24, FlxColor.WHITE, FlxTextAlign.CENTER);
        add(delayText);

        updateDisplay();
    }

    function updateDisplay():Void
    {
        modeText.text = comboMode ? "COMBO POSITION" : "NOTE DELAY";

        rating.x = (FlxG.width - rating.width) * 0.5 + comboOffset[0];
        rating.y = 230 + comboOffset[1];

        combo.x = (FlxG.width - combo.width) * 0.5 + comboOffset[2];
        combo.y = 310 + comboOffset[3];

        info.text = comboMode
            ? "Selected offset: " + ["Rating X", "Rating Y", "Numbers X", "Numbers Y"][selectedOffset] + "\nARROWS: Move    TAB: Change Element    R: Reset"
            : "LEFT/RIGHT: Change Delay    HOLD: Adjust Faster    R: Reset";

        delayText.text = "Current offset: " + noteOffset + " ms";
    }

    function changeComboOffset(direction:Int):Void
    {
        comboOffset[selectedOffset] += direction;
        updateDisplay();
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (FlxG.keys.justPressed.TAB || FlxG.keys.justPressed.ENTER)
        {
            comboMode = !comboMode;
            holdTime = 0;
            updateDisplay();
        }

        if (comboMode)
        {
            var step = FlxG.keys.pressed.SHIFT ? 10 : 1;

            if (FlxG.keys.justPressed.LEFT)
                changeComboOffset(-step);

            if (FlxG.keys.justPressed.RIGHT)
                changeComboOffset(step);

            if (FlxG.keys.justPressed.UP)
                changeComboOffset(-step);

            if (FlxG.keys.justPressed.DOWN)
                changeComboOffset(step);

            if (FlxG.keys.justPressed.W)
                selectedOffset = 1;

            if (FlxG.keys.justPressed.A)
                selectedOffset = 0;

            if (FlxG.keys.justPressed.S)
                selectedOffset = 3;

            if (FlxG.keys.justPressed.D)
                selectedOffset = 2;

            if (FlxG.keys.justPressed.R)
            {
                comboOffset = [0, 0, 0, 0];
                updateDisplay();
            }
        }
        else
        {
            var direction = 0;

            if (FlxG.keys.pressed.LEFT)
                direction = -1;

            if (FlxG.keys.pressed.RIGHT)
                direction = 1;

            if (direction != 0)
            {
                holdTime += elapsed;

                var speed = holdTime > 0.5 ? 10 : 1;
                noteOffset += direction * speed;
                noteOffset = Std.int(Math.max(-500, Math.min(500, noteOffset)));
                updateDisplay();
            }
            else
            {
                holdTime = 0;
            }

            if (FlxG.keys.justPressed.R)
            {
                noteOffset = 0;
                holdTime = 0;
                updateDisplay();
            }
        }

        if (FlxG.keys.justPressed.ESCAPE || FlxG.keys.justPressed.BACKSPACE)
        {
            FlxG.sound.playMusic("assets/music/freakyMenu.ogg", 1, true);
            FlxG.switchState(() -> new OptionsState());
        }
    }

    public static function getNoteOffset():Int
    {
        return noteOffset;
    }

    public static function getComboOffset():Array<Int>
    {
        return comboOffset.copy();
    }
}
