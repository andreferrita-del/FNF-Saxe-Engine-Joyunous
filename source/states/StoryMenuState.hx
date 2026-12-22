
package states;

import backend.SaxeWeek;

import flixel.FlxG;
import flixel.FlxState;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;
import flixel.util.FlxColor;

#if mobile
import ui.FlxVirtualPad;
import ui.FlxVirtualPad.FlxDPadMode;
import ui.FlxVirtualPad.FlxActionMode;
#end

class StoryMenuState extends FlxState
{
    public static var curWeek:Int = 0;
    public static var curDifficulty:Int = 1;

    public static var weekCompleted:Map<String, Bool> =
        new Map<String, Bool>();

    var weeks:Array<SaxeWeek> = [];
    var weekTexts:Array<FlxText> = [];

    var titleText:FlxText;
    var weekTitle:FlxText;
    var songsText:FlxText;
    var difficultyText:FlxText;
    var characterText:FlxText;
    var emptyText:FlxText;

    var background:FlxSprite;
    var selected:Bool = false;

    #if mobile
    var mobilePad:FlxVirtualPad;

    var lastUp:Bool = false;
    var lastDown:Bool = false;
    var lastLeft:Bool = false;
    var lastRight:Bool = false;
    var lastAccept:Bool = false;
    var lastBack:Bool = false;
    #end

    override public function create():Void
    {
        super.create();

        FlxG.mouse.visible = true;

        weeks = SaxeWeek.loadAll();

        background = new FlxSprite();
        background.loadGraphic("assets/images/menu-ui/menuBG.png");
        background.setGraphicSize(FlxG.width, FlxG.height);
        background.updateHitbox();
        background.screenCenter();

        add(background);

        var darkOverlay:FlxSprite = new FlxSprite()
            .makeGraphic(
                FlxG.width,
                FlxG.height,
                0x99000000
            );

        add(darkOverlay);

        titleText = new FlxText(
            0,
            20,
            FlxG.width,
            "STORY MODE"
        );

        titleText.setFormat(
            null,
            36,
            FlxColor.WHITE,
            FlxTextAlign.CENTER
        );

        add(titleText);

        if (weeks.length == 0)
        {
            emptyText = new FlxText(
                0,
                250,
                FlxG.width,
                "NO WEEKS FOUND\n\nPut your week JSON files in:\nassets/data/weeks/"
            );

            emptyText.setFormat(
                null,
                22,
                FlxColor.WHITE,
                FlxTextAlign.CENTER
            );

            add(emptyText);
        }
        else
        {
            if (curWeek >= weeks.length || curWeek < 0)
                curWeek = 0;

            createWeekList();
            createInformation();
            updateWeek();
        }

        #if mobile
        createMobileControls();
        #end
    }

    #if mobile
    function createMobileControls():Void
    {
        mobilePad = new FlxVirtualPad(
            FlxDPadMode.FULL,
            FlxActionMode.A_B
        );
        add(mobilePad);
    }
    #end

    function createWeekList():Void
    {
        var startY:Float = 150;

        for (i in 0...weeks.length)
        {
            var item:FlxText = new FlxText(
                30,
                startY + i * 55,
                350,
                weeks[i].weekName
            );

            item.setFormat(
                null,
                24,
                FlxColor.WHITE,
                FlxTextAlign.LEFT
            );

            item.ID = i;

            weekTexts.push(item);
            add(item);
        }
    }

    function createInformation():Void
    {
        weekTitle = new FlxText(400, 160, 450, "");

        weekTitle.setFormat(
            null,
            32,
            FlxColor.YELLOW,
            FlxTextAlign.CENTER
        );

        add(weekTitle);

        characterText = new FlxText(400, 220, 450, "");

        characterText.setFormat(
            null,
            20,
            FlxColor.WHITE,
            FlxTextAlign.CENTER
        );

        add(characterText);

        songsText = new FlxText(400, 290, 450, "");

        songsText.setFormat(
            null,
            22,
            FlxColor.WHITE,
            FlxTextAlign.CENTER
        );

        add(songsText);

        difficultyText = new FlxText(400, 520, 450, "");

        difficultyText.setFormat(
            null,
            24,
            FlxColor.YELLOW,
            FlxTextAlign.CENTER
        );

        add(difficultyText);

        var footer:FlxText = new FlxText(
            0,
            FlxG.height - 35,
            FlxG.width,
            "UP/DOWN: WEEK   LEFT/RIGHT: DIFFICULTY   ENTER/A: SELECT   ESC/B: BACK"
        );

        footer.setFormat(
            null,
            12,
            FlxColor.WHITE,
            FlxTextAlign.CENTER
        );

        add(footer);
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (selected)
            return;

        if (weeks.length == 0)
        {
            var emptyBack:Bool = FlxG.keys.justPressed.ESCAPE;

            #if mobile
            var padBackEmpty:Bool = mobilePad.buttonB.pressed;

            emptyBack = emptyBack ||
                (padBackEmpty && !lastBack);

            lastBack = padBackEmpty;
            #end

            if (emptyBack)
                FlxG.switchState(() -> new MainMenuState());

            return;
        }

        var up:Bool = FlxG.keys.justPressed.UP;
        var down:Bool = FlxG.keys.justPressed.DOWN;

        var left:Bool = FlxG.keys.justPressed.LEFT;
        var right:Bool = FlxG.keys.justPressed.RIGHT;

        var accept:Bool =
            FlxG.keys.justPressed.ENTER ||
            FlxG.keys.justPressed.SPACE;

        var back:Bool = FlxG.keys.justPressed.ESCAPE;

        #if mobile
        var padUp:Bool = mobilePad.buttonUp.pressed;
        var padDown:Bool = mobilePad.buttonDown.pressed;

        var padLeft:Bool = mobilePad.buttonLeft.pressed;
        var padRight:Bool = mobilePad.buttonRight.pressed;

        var padAccept:Bool = mobilePad.buttonA.pressed;
        var padBack:Bool = mobilePad.buttonB.pressed;

        up = up || (padUp && !lastUp);
        down = down || (padDown && !lastDown);

        left = left || (padLeft && !lastLeft);
        right = right || (padRight && !lastRight);

        accept = accept || (padAccept && !lastAccept);
        back = back || (padBack && !lastBack);

        lastUp = padUp;
        lastDown = padDown;

        lastLeft = padLeft;
        lastRight = padRight;

        lastAccept = padAccept;
        lastBack = padBack;
        #end

        if (up)
            changeWeek(-1);

        if (down)
            changeWeek(1);

        if (left)
            changeDifficulty(-1);

        if (right)
            changeDifficulty(1);

        if (back)
        {
            FlxG.switchState(
                () -> new MainMenuState()
            );

            return;
        }

        if (accept)
            selectWeek();
    }

    function changeWeek(change:Int):Void
    {
        if (weeks.length == 0)
            return;

        curWeek += change;

        if (curWeek >= weeks.length)
            curWeek = 0;

        if (curWeek < 0)
            curWeek = weeks.length - 1;

        updateWeek();

        FlxG.sound.play(
            "assets/sounds/menus/scrollMenu.ogg",
            0.7
        );
    }

    function changeDifficulty(change:Int):Void
    {
        var difficulties:Array<String> =
            weeks[curWeek].difficulties;

        if (difficulties == null || difficulties.length == 0)
            return;

        curDifficulty += change;

        if (curDifficulty >= difficulties.length)
            curDifficulty = 0;

        if (curDifficulty < 0)
            curDifficulty = difficulties.length - 1;

        updateWeek();

        FlxG.sound.play(
            "assets/sounds/menus/scrollMenu.ogg",
            0.7
        );
    }

    function updateWeek():Void
    {
        if (weeks.length == 0)
            return;

        var week:SaxeWeek = weeks[curWeek];

        for (item in weekTexts)
        {
            item.color = item.ID == curWeek
                ? FlxColor.YELLOW
                : FlxColor.WHITE;
        }

        weekTitle.text = week.storyName.toUpperCase();

        characterText.text =
            "CHARACTERS: " +
            week.weekCharacters.join(" / ");

        songsText.text = "TRACKLIST\n\n";

        for (song in week.songs)
        {
            songsText.text +=
                song.name.toUpperCase() + "\n";
        }

        if (week.difficulties != null &&
            week.difficulties.length > 0)
        {
            if (curDifficulty >= week.difficulties.length ||
                curDifficulty < 0)
            {
                curDifficulty = 0;
            }

            difficultyText.text =
                "< " +
                week.difficulties[curDifficulty].toUpperCase() +
                " >";
        }
        else
        {
            curDifficulty = 0;
            difficultyText.text = "NO DIFFICULTIES";
        }
    }

    function selectWeek():Void
    {
        if (weeks.length == 0)
            return;

        var week:SaxeWeek = weeks[curWeek];

        if (week.songs == null || week.songs.length == 0)
        {
            trace("This week has no songs.");
            return;
        }

        selected = true;

        FlxG.sound.play(
            "assets/sounds/menus/confirmMenu.ogg",
            0.7
        );

        trace("Selected week: " + week.fileName);

        if (week.difficulties != null &&
            week.difficulties.length > 0)
        {
            trace(
                "Difficulty: " +
                week.difficulties[curDifficulty]
            );
        }

        
        FlxG.switchState(
            () -> new PlayState("tutorial")
        );
    }
}
