
package options;

using StringTools;

import flixel.FlxG;
import flixel.FlxSubState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;
import flixel.util.FlxColor;
import flixel.FlxSprite;

class BaseOptionsMenu extends FlxSubState
{
    public var title:String;
    public var optionsArray:Array<Option>;

    var curSelected:Int = 0;
    var grpOptions:FlxTypedGroup<Alphabet>;
    var grpValues:FlxTypedGroup<FlxText>;
    var descText:FlxText;
    var bg:FlxSprite;

    public function new(title:String, options:Array<Option>)
    {
        super();
        this.title = title;
        this.optionsArray = options;
    }

    override public function create():Void
    {
        super.create();

        bg = new FlxSprite().loadGraphic("assets/images/menu-ui/menuDesat.png");
        bg.color = 0xFFEA71FD;
        bg.setGraphicSize(FlxG.width, FlxG.height);
        bg.updateHitbox();
        add(bg);

        var titleText = new FlxText(0, 25, FlxG.width, title, 32);
        titleText.setFormat(null, 32, FlxColor.WHITE, FlxTextAlign.CENTER);
        add(titleText);

        grpOptions = new FlxTypedGroup<Alphabet>();
        add(grpOptions);

        grpValues = new FlxTypedGroup<FlxText>();
        add(grpValues);

        for (i in 0...optionsArray.length)
        {
            var option = optionsArray[i];

            var item = new Alphabet(80, 130 + i * 65, option.name, true);
            item.isMenuItem = true;
            item.targetY = i;
            item.alpha = 0.6;
            grpOptions.add(item);

            var value = new FlxText(FlxG.width - 330, 145 + i * 65, 280, getOptionValue(option), 22);
            value.setFormat(null, 22, FlxColor.WHITE, FlxTextAlign.RIGHT);
            grpValues.add(value);

            if (i == 0)
            {
                item.alpha = 1;
                value.alpha = 1;
            }
        }

        descText = new FlxText(40, FlxG.height - 105, FlxG.width - 80, "", 18);
        descText.setFormat(null, 18, FlxColor.WHITE, FlxTextAlign.CENTER);
        add(descText);

        changeSelection(0);
    }

    function getOptionValue(option:Option):String
    {
        var value:Dynamic = option.getValue();

        if (option.type == "bool")
            return value == true ? "ON" : "OFF";

        if (option.type == "percent")
            value = Math.round(value * 100);

        return option.displayFormat.replace("%v", Std.string(value)).replace("%d", Std.string(option.defaultValue));
    }

    function refreshValues():Void
    {
        for (i in 0...optionsArray.length)
        {
            grpValues.members[i].text = getOptionValue(optionsArray[i]);
        }
    }

    function changeSelection(change:Int):Void
    {
        if (optionsArray.length == 0)
            return;

        curSelected += change;

        if (curSelected < 0)
            curSelected = optionsArray.length - 1;

        if (curSelected >= optionsArray.length)
            curSelected = 0;

        for (i in 0...grpOptions.length)
        {
            var selected = i == curSelected;
            grpOptions.members[i].alpha = selected ? 1 : 0.6;
            grpValues.members[i].alpha = selected ? 1 : 0.6;
        }

        descText.text = optionsArray[curSelected].description;
        FlxG.sound.play("assets/sounds/menus/scrollMenu.ogg", 0.7);
    }

    function changeOption(direction:Int):Void
    {
        var option = optionsArray[curSelected];

        if (option.type == "bool")
        {
            option.setValue(option.getValue() != true);
        }
        else
        {
            option.changeValueBy(direction);
        }

        if (option.onChange != null)
            option.onChange();

        refreshValues();
        FlxG.sound.play("assets/sounds/menus/scrollMenu.ogg", 0.7);
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (FlxG.keys.justPressed.UP)
            changeSelection(-1);

        if (FlxG.keys.justPressed.DOWN)
            changeSelection(1);

        if (FlxG.keys.justPressed.LEFT)
            changeOption(-1);

        if (FlxG.keys.justPressed.RIGHT || FlxG.keys.justPressed.ENTER || FlxG.keys.justPressed.SPACE)
        {
            if (optionsArray[curSelected].type == "bool")
                changeOption(1);
            else if (FlxG.keys.justPressed.RIGHT)
                changeOption(1);
        }

        if (FlxG.keys.justPressed.R)
        {
            for (option in optionsArray)
            {
                option.setValue(option.defaultValue);

                if (option.type == "string" && option.options != null)
                    option.curOption = option.options.indexOf(option.getValue());

                if (option.onChange != null)
                    option.onChange();
            }

            refreshValues();
        }

        if (FlxG.keys.justPressed.ESCAPE || FlxG.keys.justPressed.BACKSPACE)
        {
            FlxG.sound.play("assets/sounds/menus/cancelMenu.ogg", 0.7);
            close();
        }
    }
}
