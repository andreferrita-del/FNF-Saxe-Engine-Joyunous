
package states;

using StringTools;

import flixel.FlxG;
import openfl.utils.Assets;
import flixel.FlxState;
import flixel.FlxSprite;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.group.FlxGroup.FlxTypedGroup;

#if mobile
import ui.FlxVirtualPad;
import ui.FlxVirtualPad.FlxDPadMode;
import ui.FlxVirtualPad.FlxActionMode;
#end

import backend.SaxeWeek;

class FreeplayState extends FlxState
{
    private var weeks:Array<SaxeWeek> = [];
    private var songs:Array<FreeplaySong> = [];

    private var songGroup:FlxTypedGroup<FlxText>;

    private var background:FlxSprite;
    private var backgroundTween:FlxTween;

    private var titleText:FlxText;
    private var infoText:FlxText;
    private var difficultyText:FlxText;
    private var helpText:FlxText;
    private var botplayText:FlxText;

    private var curSelected:Int = 0;
    private var curDifficulty:Int = 0;

    private var botplayEnabled:Bool = false;

    private var difficulties:Array<String> = ["Normal"];

    private var songTweens:Array<FlxTween> = [];

    private var songSpacing:Float = 55;
    private var selectedY:Float = 350;

    #if mobile
    private var mobilePad:FlxVirtualPad;
    private var lastUp:Bool = false;
    private var lastDown:Bool = false;
    #end

    override public function create():Void
    {
        super.create();

        persistentUpdate = true;

        loadWeeks();

        createBackground();
        createHeader();
        createSongList();
        createInformation();
        createHelpText();
        createBotplayText();

        #if mobile
        createMobileControls();
        #end

        if (songs.length > 0)
            changeSelection(0, false);
        else
            showEmptyMessage();
    }

    // 
    private function parseSongColor(value:Dynamic):Int
    {
        if (value == null)
            return FlxColor.WHITE;

        var colorString:String = StringTools.trim(Std.string(value));

        if (colorString == "")
            return FlxColor.WHITE;

        if (colorString.startsWith("#"))
            colorString = colorString.substr(1);
        else if (colorString.startsWith("0x"))
            colorString = colorString.substr(2);

        var rgb:Null<Int> = Std.parseInt("0x" + colorString);

        if (rgb == null)
            return FlxColor.WHITE;

        return 0xFF000000 | (rgb & 0xFFFFFF);
    }

    private function createBackground():Void
    {
        background = new FlxSprite();

        var backgroundPath:String = "assets/images/menu-ui/menuDesat.png";

        if (Assets.exists(backgroundPath))
        {
            background.loadGraphic(backgroundPath);
            background.setGraphicSize(FlxG.width, FlxG.height);
            background.updateHitbox();
        }
        else
        {
            trace("Freeplay background not found: " + backgroundPath);

            background.makeGraphic(
                FlxG.width,
                FlxG.height,
                FlxColor.WHITE
            );
        }

        background.color = FlxColor.WHITE;
        background.alpha = 1;
        background.scrollFactor.set(0, 0);
        background.cameras = [FlxG.camera];

        add(background);
    }

    private function smoothBackgroundColor(targetColor:Int):Void
    {
        if (background == null)
            return;

        if (backgroundTween != null)
        {
            backgroundTween.cancel();
            backgroundTween = null;
        }

        backgroundTween = FlxTween.color(
            background,
            1.0,
            background.color,
            targetColor,
            {
                ease: FlxEase.sineInOut,
                onComplete: function(tween:FlxTween)
                {
                    backgroundTween = null;
                }
            }
        );
    }

    private function loadWeeks():Void
    {
        weeks = SaxeWeek.loadAll();
        songs = [];

        trace("Freeplay: " + weeks.length + " weeks found.");

        for (weekIndex in 0...weeks.length)
        {
            var week:SaxeWeek = weeks[weekIndex];

            if (week == null)
                continue;

            if (!week.freeplay)
                continue;

            if (week.songs == null)
                continue;

            trace("Freeplay: Loading week: " + week.weekName);

            for (song in week.songs)
            {
                if (song == null || song.name == null || song.name == "")
                    continue;

                var character:String = song.character;

                if (character == null || character == "")
                    character = "bf";

                songs.push(new FreeplaySong(
                    song.name,
                    character,
                    weekIndex,
                    week.weekName,
                    parseSongColor(song.color)
                ));

                trace("Freeplay: Song loaded: " + song.name);
            }
        }

        trace("Freeplay: Total songs loaded: " + songs.length);
    }

    private function createHeader():Void
    {
        titleText = new FlxText(
            0,
            25,
            FlxG.width,
            "FREEPLAY",
            42
        );

        titleText.setFormat(
            null,
            42,
            FlxColor.WHITE,
            CENTER,
            FlxTextBorderStyle.OUTLINE,
            FlxColor.BLACK
        );

        add(titleText);
    }

    private function createSongList():Void
    {
        songGroup = new FlxTypedGroup<FlxText>();
        add(songGroup);

        for (i in 0...songs.length)
        {
            var songText = new FlxText(
                80,
                selectedY + (i * songSpacing),
                650,
                songs[i].songName,
                30
            );

            songText.setFormat(
                null,
                30,
                FlxColor.WHITE,
                LEFT,
                FlxTextBorderStyle.OUTLINE,
                FlxColor.BLACK
            );

            songText.ID = i;

            songGroup.add(songText);
        }
    }

    private function createInformation():Void
    {
        infoText = new FlxText(
            0,
            90,
            FlxG.width - 40,
            "",
            22
        );

        infoText.setFormat(
            null,
            22,
            FlxColor.WHITE,
            RIGHT,
            FlxTextBorderStyle.OUTLINE,
            FlxColor.BLACK
        );

        add(infoText);

        difficultyText = new FlxText(
            0,
            FlxG.height - 110,
            FlxG.width,
            "",
            28
        );

        difficultyText.setFormat(
            null,
            28,
            FlxColor.WHITE,
            CENTER,
            FlxTextBorderStyle.OUTLINE,
            FlxColor.BLACK
        );

        add(difficultyText);
    }

    private function createHelpText():Void
    {
        helpText = new FlxText(
            0,
            FlxG.height - 35,
            FlxG.width,
            "UP/DOWN: SELECT    LEFT/RIGHT: DIFFICULTY    Y: BOTPLAY    ENTER: PLAY    ESC: BACK",
            14
        );

        helpText.setFormat(
            null,
            14,
            FlxColor.WHITE,
            CENTER
        );

        add(helpText);
    }

    private function createBotplayText():Void
    {
        botplayText = new FlxText(
            0,
            FlxG.height - 75,
            FlxG.width,
            "",
            22
        );

        botplayText.setFormat(
            null,
            22,
            FlxColor.WHITE,
            CENTER,
            FlxTextBorderStyle.OUTLINE,
            FlxColor.BLACK
        );

        add(botplayText);

        updateBotplayText();
    }

    private function updateBotplayText():Void
    {
        botplayText.text = botplayEnabled
            ? "BOTPLAY: ON"
            : "BOTPLAY: OFF";

        botplayText.color = botplayEnabled
            ? FlxColor.LIME
            : FlxColor.RED;
    }

    #if mobile
    private function createMobileControls():Void
    {
        mobilePad = new FlxVirtualPad(
            FlxDPadMode.UP_DOWN,
            FlxActionMode.A_B_X
        );

        add(mobilePad);
    }
    #end

    private function showEmptyMessage():Void
    {
        var emptyText = new FlxText(
            0,
            FlxG.height / 2 - 20,
            FlxG.width,
            "NO SONGS FOUND",
            32
        );

        emptyText.setFormat(
            null,
            32,
            FlxColor.WHITE,
            CENTER
        );

        add(emptyText);
    }

    private function updateSongPositions():Void
    {
        if (songGroup == null)
            return;

        for (tween in songTweens)
        {
            if (tween != null)
                tween.cancel();
        }

        songTweens = [];

        for (item in songGroup.members)
        {
            if (item == null)
                continue;

            var targetY:Float =
                selectedY + ((item.ID - curSelected) * songSpacing);

            var tween = FlxTween.tween(
                item,
                {y: targetY},
                0.35,
                {
                    ease: FlxEase.quadOut
                }
            );

            songTweens.push(tween);
        }
    }

    private function changeSelection(
        change:Int = 0,
        updateDifficulty:Bool = true
    ):Void
    {
        if (songs.length == 0)
            return;

        curSelected += change;

        if (curSelected < 0)
            curSelected = songs.length - 1;

        if (curSelected >= songs.length)
            curSelected = 0;

        var selectedSong:FreeplaySong = songs[curSelected];

        smoothBackgroundColor(selectedSong.color);

        for (item in songGroup.members)
        {
            if (item == null)
                continue;

            item.alpha = 0.55;
            item.color = FlxColor.WHITE;

            if (item.ID == curSelected)
            {
                item.alpha = 1;
                item.color = FlxColor.YELLOW;
            }
        }

        infoText.text =
            "SONG: " + selectedSong.songName +
            "\nWEEK: " + selectedSong.weekName +
            "\nCHARACTER: " + selectedSong.character;

        if (updateDifficulty)
        {
            curDifficulty = 0;
            loadDifficulties();
        }

        updateDifficultyText();
        updateSongPositions();
    }

    private function loadDifficulties():Void
    {
        difficulties = ["Normal"];

        if (curSelected < 0 || curSelected >= songs.length)
            return;

        var weekIndex:Int = songs[curSelected].week;

        if (weekIndex < 0 || weekIndex >= weeks.length)
            return;

        var week:SaxeWeek = weeks[weekIndex];

        if (week.difficulties == null || week.difficulties.length == 0)
            return;

        var result:Array<String> = [];

        for (difficulty in week.difficulties)
        {
            if (difficulty == null)
                continue;

            var value:String = StringTools.trim(difficulty);

            if (value.length > 0)
                result.push(value);
        }

        if (result.length > 0)
            difficulties = result;

        var defaultDifficulty:String = week.defaultDifficulty;

        if (defaultDifficulty != null)
        {
            var defaultIndex:Int = difficulties.indexOf(defaultDifficulty);

            if (defaultIndex >= 0)
                curDifficulty = defaultIndex;
        }

        if (curDifficulty >= difficulties.length)
            curDifficulty = 0;
    }

    private function changeDifficulty(change:Int):Void
    {
        if (difficulties.length == 0)
            return;

        curDifficulty += change;

        if (curDifficulty < 0)
            curDifficulty = difficulties.length - 1;

        if (curDifficulty >= difficulties.length)
            curDifficulty = 0;

        updateDifficultyText();
    }

    private function updateDifficultyText():Void
    {
        if (difficulties.length == 0)
            return;

        difficultyText.text = "< " + difficulties[curDifficulty] + " >";
    }

    private function toggleBotplay():Void
    {
        botplayEnabled = !botplayEnabled;
        updateBotplayText();
    }

    private function selectSong():Void
    {
        if (songs.length == 0)
            return;

        var song:FreeplaySong = songs[curSelected];

        trace("Song: " + song.songName);
        trace("Week: " + song.weekName);
        trace("Difficulty: " + difficulties[curDifficulty]);
        trace("Botplay: " + botplayEnabled);

        var playState = new PlayState(song.songName);
        playState.cpuControlled = botplayEnabled;

        FlxG.switchState(() -> playState);
    }

    private function goBack():Void
    {
        FlxG.switchState(
            () -> new MainMenuState()
        );
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (songs.length == 0)
        {
            if (FlxG.keys.justPressed.ESCAPE)
                goBack();

            return;
        }

        var up:Bool = FlxG.keys.justPressed.UP;
        var down:Bool = FlxG.keys.justPressed.DOWN;

        var left:Bool = FlxG.keys.justPressed.LEFT;
        var right:Bool = FlxG.keys.justPressed.RIGHT;

        var accept:Bool = FlxG.keys.justPressed.ENTER;
        var back:Bool = FlxG.keys.justPressed.ESCAPE;

        var toggle:Bool = FlxG.keys.justPressed.Y;

        #if mobile
        var padUp:Bool = mobilePad.buttonUp.pressed;
        var padDown:Bool = mobilePad.buttonDown.pressed;

        var padAccept:Bool = mobilePad.buttonA.justPressed;
        var padBack:Bool = mobilePad.buttonB.justPressed;
        var padToggle:Bool = mobilePad.buttonX.justPressed;

        up = up || (padUp && !lastUp);
        down = down || (padDown && !lastDown);

        accept = accept || padAccept;
        back = back || padBack;
        toggle = toggle || padToggle;

        lastUp = padUp;
        lastDown = padDown;
        #end

        if (up)
            changeSelection(-1);

        if (down)
            changeSelection(1);

        if (left)
            changeDifficulty(-1);

        if (right)
            changeDifficulty(1);

        if (FlxG.mouse.wheel != 0)
            changeSelection(-FlxG.mouse.wheel);

        if (toggle)
            toggleBotplay();

        if (accept)
            selectSong();

        if (back)
            goBack();
    }

    override public function destroy():Void
    {
        if (backgroundTween != null)
        {
            backgroundTween.cancel();
            backgroundTween = null;
        }

        for (tween in songTweens)
        {
            if (tween != null)
                tween.cancel();
        }

        songTweens = [];

        super.destroy();
    }
}

class FreeplaySong
{
    public var songName:String;
    public var character:String;
    public var week:Int;
    public var weekName:String;
    public var color:Int;

    public function new(
        songName:String,
        character:String,
        week:Int,
        weekName:String,
        ?color:Int = -7179779
    )
    {
        this.songName = songName;
        this.character = character;
        this.week = week;
        this.weekName = weekName;
        this.color = color;
    }
}
