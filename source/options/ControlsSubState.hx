
package options;

using StringTools;

import flixel.FlxG;
import flixel.FlxSubState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;
import flixel.util.FlxColor;
import flixel.input.keyboard.FlxKey;
import haxe.ds.StringMap;

class ControlsSubState extends FlxSubState
{
    static var bindings:StringMap<Array<FlxKey>> = new StringMap<Array<FlxKey>>();

    static var actions:Array<Array<String>> = [
        ["NOTES"],
        ["Left", "note_left"],
        ["Down", "note_down"],
        ["Up", "note_up"],
        ["Right", "note_right"],
        [""],
        ["UI"],
        ["Left", "ui_left"],
        ["Down", "ui_down"],
        ["Up", "ui_up"],
        ["Right", "ui_right"],
        [""],
        ["Accept", "accept"],
        ["Back", "back"],
        ["Pause", "pause"],
        ["Reset", "reset"]
    ];

    var items:FlxTypedGroup<FlxText>;
    var curSelected:Int = 1;
    var curAlt:Bool = false;
    var rebinding:Bool = false;
    var bindTimer:Float = 0;
    var statusText:FlxText;

    public function new()
    {
        super();

        initializeBindings();
    }

    static function initializeBindings():Void
    {
        var defaults:Array<Array<Dynamic>> = [
            ["note_left", FlxKey.A, FlxKey.LEFT],
            ["note_down", FlxKey.S, FlxKey.DOWN],
            ["note_up", FlxKey.W, FlxKey.UP],
            ["note_right", FlxKey.D, FlxKey.RIGHT],
            ["ui_left", FlxKey.LEFT, FlxKey.A],
            ["ui_down", FlxKey.DOWN, FlxKey.S],
            ["ui_up", FlxKey.UP, FlxKey.W],
            ["ui_right", FlxKey.RIGHT, FlxKey.D],
            ["accept", FlxKey.ENTER, FlxKey.SPACE],
            ["back", FlxKey.ESCAPE, FlxKey.BACKSPACE],
            ["pause", FlxKey.ENTER, FlxKey.P],
            ["reset", FlxKey.R, FlxKey.NONE]
        ];

        for (entry in defaults)
        {
            var name:String = entry[0];

            if (!bindings.exists(name))
                bindings.set(name, [cast entry[1], cast entry[2]]);
        }
    }

    override public function create():Void
    {
        super.create();

        var background = new FlxText(0, 25, FlxG.width, "CONTROLS", 32);
        background.setFormat(null, 32, FlxColor.WHITE, FlxTextAlign.CENTER);
        add(background);

        items = new FlxTypedGroup<FlxText>();
        add(items);

        for (i in 0...actions.length)
        {
            var name = actions[i][0];

            if (name == "")
            {
                var separator = new FlxText(30, 115 + i * 31, FlxG.width - 60, "", 18);
                items.add(separator);
                continue;
            }

            var text = new FlxText(35, 115 + i * 31, FlxG.width - 70, "", 19);
            text.text = name;

            if (actions[i].length > 1)
            {
                var keys = bindings.get(actions[i][1]);
                text.text += "                         " + keyName(keys[0]) + "     |     " + keyName(keys[1]);
            }

            items.add(text);
        }

        statusText = new FlxText(20, FlxG.height - 65, FlxG.width - 40, "ENTER: Change Key    LEFT/RIGHT: Select Slot    R: Reset", 16);
        statusText.setFormat(null, 16, FlxColor.WHITE, FlxTextAlign.CENTER);
        add(statusText);

        refreshSelection();
    }

    function keyName(key:FlxKey):String
    {
        return Std.string(key);
    }

    function refreshSelection():Void
    {
        var row = 0;

        for (i in 0...actions.length)
        {
            var text = items.members[i];

            if (actions[i].length < 2)
            {
                text.alpha = 0.4;
                continue;
            }

            text.alpha = i == curSelected ? 1 : 0.6;

            var keys = bindings.get(actions[i][1]);
            text.text = actions[i][0] + "                         " + keyName(keys[0]) + "     |     " + keyName(keys[1]);

            if (i == curSelected)
                text.text += curAlt ? "   <" : "   >";

            row++;
        }
    }

    function resetBindings():Void
    {
        bindings = new StringMap<Array<FlxKey>>();
        initializeBindings();
        refreshSelection();
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (rebinding)
        {
            bindTimer += elapsed;

            var key = FlxG.keys.firstJustPressed();

            if (key != FlxKey.NONE)
            {
                var keys = bindings.get(actions[curSelected][1]);
                keys[curAlt ? 1 : 0] = key;
                bindings.set(actions[curSelected][1], keys);

                rebinding = false;
                statusText.text = "ENTER: Change Key    LEFT/RIGHT: Select Slot    R: Reset";
                refreshSelection();
            }
            else if (bindTimer >= 5)
            {
                rebinding = false;
                statusText.text = "ENTER: Change Key    LEFT/RIGHT: Select Slot    R: Reset";
            }

            return;
        }

        if (FlxG.keys.justPressed.UP)
        {
            curSelected--;

            if (curSelected < 1)
                curSelected = actions.length - 1;

            while (actions[curSelected].length < 2)
                curSelected--;

            refreshSelection();
        }

        if (FlxG.keys.justPressed.DOWN)
        {
            curSelected++;

            if (curSelected >= actions.length)
                curSelected = 1;

            while (actions[curSelected].length < 2)
            {
                curSelected++;

                if (curSelected >= actions.length)
                    curSelected = 1;
            }

            refreshSelection();
        }

        if (FlxG.keys.justPressed.LEFT || FlxG.keys.justPressed.RIGHT)
        {
            curAlt = !curAlt;
            refreshSelection();
        }

        if (FlxG.keys.justPressed.ENTER || FlxG.keys.justPressed.SPACE)
        {
            rebinding = true;
            bindTimer = 0;
            statusText.text = "PRESS A KEY...";
        }

        if (FlxG.keys.justPressed.R)
            resetBindings();

        if (FlxG.keys.justPressed.ESCAPE || FlxG.keys.justPressed.BACKSPACE)
            close();
    }

    public static function getBinding(action:String):Array<FlxKey>
    {
        initializeBindings();

        if (!bindings.exists(action))
            return [FlxKey.NONE, FlxKey.NONE];

        return bindings.get(action).copy();
    }
}
