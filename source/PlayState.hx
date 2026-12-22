
package;

import flixel.FlxG;
import flixel.FlxState;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.math.FlxPoint;
import flixel.util.FlxTimer;
import flixel.ui.FlxButton;
import flixel.ui.FlxBar;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.math.FlxMath;
import flixel.input.keyboard.FlxKey;
import Song.SwagSong;
import openfl.utils.Assets;
import states.MainMenuState;
import flixel.FlxCamera;
import characters.Character;
import stages.StageManager;
import scripting.SXCManager;
import scripting.SXCValue;

using StringTools;

class PlayState extends FlxState
{
    public static var SONG:SwagSong;

    public static var instance:PlayState;

    public var curBeat:Int = -1;
    public var lastBeat:Int = -1;

    public var unspawnIndex:Int = 0;
    
    private var chartNoteIndex:Int = 0;

    public var eventLoader:EventLoader;
    
    private var activeSustains:Array<{
    var head:Note;
    var previous:Note;
    var nextTime:Float;
    var endTime:Float;
    var lane:Int;
    var mustPress:Bool;
    var noteType:String;
}> = [];

    static inline var MAX_ACTIVE_NOTES_BEFORE_SPAWN_THROTTLE:Int = 2147483647;
    static inline var MIN_SPAWN_LOOKAHEAD:Float = 50;

    public static var STRUM_X:Float = 42;
    public static var STRUM_X_MIDDLESCROLL:Float = -278;

    public var notes:SaxeNoteGroup;
    public var strumLineNotes:FlxTypedGroup<StrumNote>;
    public var playerStrums:FlxTypedGroup<StrumNote>;
    public var opponentStrums:FlxTypedGroup<StrumNote>;
    private var activeNotesByLane:Array<Array<Note>> = [
        [], [], [], [], [], [], [], []
    ];

    public var unspawnNotes:Array<Note> = [];

    public var songSpeed:Float = 1;
    public var spawnTime:Float = 2000;

    static inline var MAX_RENDERED_NOTES_PER_FRAME:Int = 1024;

    // Countdown system (not inclused broooo)
/*public var countdownTimer:FlxTimer;
public var countdownText:FlxText;

public var countdownStep:Int = 0;
public var countdownActive:Bool = false;

public var countdownEnabled:Bool = true;
public var countdownInterval:Float = 0.7;*/

    public var health:Float = 1;
    public var combo:Int = 0;
    public var songScore:Int = 0;
    public var songMisses:Int = 0;

    public var sxc:SXCManager;
    public var lastStep:Int = -1;

    public var iconP1Character:String = "bf";
    public var iconP2Character:String = "dad";

#if mobile
var mobileArrows:Array<FlxSprite> = [];
var mobilePressed:Array<Bool> = [false, false, false, false];

// 
var mobileTouchLanes:Map<Int, Int> = new Map<Int, Int>();
#end
    // Camera system
    public var camFollow:FlxPoint;
    public var camFollowPos:FlxPoint;
    public var cameraLerp:Float = 4.5;
    public var cameraEnabled:Bool = true;

    // Camera Beat Settings
public var cameraBeatEnabled:Bool = true;
public var cameraBeatZoom:Float = 0.015;
public var hudBeatZoom:Float = 0.03;

public var defaultCamZoom:Float = 1;
public var defaultHudZoom:Float = 1;

    public var camGame:FlxCamera;
    public var camHUD:FlxCamera;
    public var camOther:FlxCamera;

    public var sicks:Int = 0;
    public var goods:Int = 0;
    public var bads:Int = 0;
    public var shits:Int = 0;

    public var stageManager:StageManager;

    public var cpuControlled:Bool = false;
    public var practiceMode:Bool = false;

    public var generatedMusic:Bool = false;
    public var startedCountdown:Bool = false;
    public var endingSong:Bool = false;

    public var downScroll:Bool = false;
    public var middleScroll:Bool = true;

    public var receptorY:Float = 570;
    public var scrollSpeed:Float = 0.45;

    public var scoreTxt:FlxText;
    public var healthTxt:FlxText;
    public var songTxt:FlxText;
    public var songNaming:String;

    // Health Icons
    // Health Bar
public var healthBar:FlxBar;

// Health Icons
public var iconP1:FlxSprite;
public var iconP2:FlxSprite;

private var iconP1BaseScale:Float = 1;
private var iconP2BaseScale:Float = 1;
// Countdown system
public var countdownTimer:FlxTimer;
public var countdownSprite:FlxSprite;

public var countdownStep:Int = 0;
public var countdownActive:Bool = false;
public var countdownEnabled:Bool = true;
public var countdownInterval:Float = 0.7;
    #if mobile
var mobileButtons:Array<FlxButton> = [];

var mobileColors:Array<FlxColor> = [
    FlxColor.BLUE,
    FlxColor.LIME,
    FlxColor.PURPLE,
    FlxColor.RED
];
#end

    public var boyfriend:Character;
    public var dad:Character;
    public var gf:Character;
    public var singAnimations:Array<String> = [
    "singLEFT",
    "singDOWN",
    "singUP",
    "singRIGHT"
    ];

    public var background:FlxSprite;
    
    var laneKeys:Array<FlxKey> = [
        FlxKey.LEFT,
        FlxKey.DOWN,
        FlxKey.UP,
        FlxKey.RIGHT
    ];

    var alternateKeys:Array<FlxKey> = [
        FlxKey.A,
        FlxKey.S,
        FlxKey.W,
        FlxKey.D
    ];

    public function new(songming:String)
    {
        super();
        songNaming = songming;
    }

    override public function create():Void
    {
        super.create();

        instance = this;

        createCameras();

        if (songNaming == null || songNaming.trim().length == 0)
    throw "Saxe: Invalid song name!";

SONG = Song.loadFromJson(songNaming);

trace("[Saxe] Current song: " + SONG.song);
trace("[Saxe] Requested song: " + songNaming);

        Conductor.mapBPMChanges(SONG);
        Conductor.changeBPM(SONG.bpm);

        Conductor.songPosition = 0;
        Conductor.lastSongPos = 0;

        songSpeed = SONG.speed;

var stageName:String = SONG.stage;

if (stageName == null || stageName.length == 0)
    stageName = "stage";

stageManager = new StageManager(this);
add(stageManager);

stageManager.loadStage(stageName);

if (stageManager.cameraZoom > 0)
    camGame.zoom = stageManager.cameraZoom;

defaultCamZoom = camGame.zoom;
defaultHudZoom = camHUD.zoom;


trace("Saxe: Loaded Stage: " + stageName);
        
        createCharacters();

camFollow = FlxPoint.get();
camFollowPos = FlxPoint.get();

if (SONG.song.toLowerCase() == "tutorial")
    moveCameraToCharacter(gf);
else
    moveCameraToCharacter(dad);

camFollowPos.copyFrom(camFollow);


        createReceptors();
createGroups();

generateSong();
createHUD();

eventLoader = new EventLoader(this);
eventLoader.load(SONG.song);
        
        sxc = new SXCManager();
        
        sxc.installGameplayAPI(this);
        sxc.executeSongScripts(SONG.song);
        sxc.call("onCreate");

        startedCountdown = false;
generatedMusic = false;

startCountdown();
    }

    function updateBotplayNotes():Void
{
    if (!cpuControlled)
        return;

    if (!generatedMusic || !startedCountdown || endingSong)
        return;

    for (lane in 0...4)
    {
        var laneNotes = activeNotesByLane[lane];
        var i = laneNotes.length - 1;

        while (i >= 0)
        {
            var note = laneNotes[i];

            if (!note.exists || note.wasGoodHit || note.tooLate)
            {
                i--;
                continue;
            }

            if (note.strumTime <= Conductor.songPosition)
            {
                if (!note.isSustainNote)
                    playReceptorAnimation(note.noteData, "confirm");

                goodNoteHit(note);
            }

            i--;
        }
    }
}

    function startCountdown():Void
{
    if (countdownActive || startedCountdown)
        return;

    if (!countdownEnabled)
    {
        finishCountdown();
        return;
    }

    countdownActive = true;
    countdownStep = 0;

    startedCountdown = false;
    generatedMusic = false;

    countdownInterval = 60 / SONG.bpm;

    if (countdownInterval <= 0)
        countdownInterval = 0.7;

    countdownTimer = new FlxTimer();

    showCountdownImage("ready");
    playCountdownSound("intro3");

    countdownTimer.start(
        countdownInterval,
        function(timer:FlxTimer)
        {
            countdownStep++;

            switch (countdownStep)
            {
                case 1:
                    showCountdownImage("set");
                    playCountdownSound("intro2");

                case 2:
                    showCountdownImage("go");
                    playCountdownSound("intro1");

                case 3:
                    playCountdownSound("introGo");
                    finishCountdown();
            }
        },
        3
    );
}

function showCountdownImage(name:String):Void
{
    if (countdownSprite != null)
    {
        FlxTween.cancelTweensOf(countdownSprite);
        FlxTween.cancelTweensOf(countdownSprite.scale);

        remove(countdownSprite, true);
        countdownSprite.destroy();
        countdownSprite = null;
    }

    var path:String = "assets/images/play/" + name + ".png";

    if (!Assets.exists(path))
    {
        trace("Saxe Countdown: Image not found: " + path);
        return;
    }

    countdownSprite = new FlxSprite();

    countdownSprite.loadGraphic(Assets.getBitmapData(path));
    countdownSprite.updateHitbox();

    countdownSprite.screenCenter();
    countdownSprite.scrollFactor.set(0, 0);
    countdownSprite.cameras = [camHUD];

    countdownSprite.alpha = 0;
    countdownSprite.scale.set(1.3, 1.3);

    add(countdownSprite);

    FlxTween.tween(
        countdownSprite,
        {alpha: 1},
        0.15,
        {ease: FlxEase.quadOut}
    );

    FlxTween.tween(
        countdownSprite.scale,
        {x: 1, y: 1},
        0.25,
        {ease: FlxEase.backOut}
    );
}

function playCountdownSound(name:String):Void
{
    var path:String = "assets/sound/intro/" + name + ".ogg";

    if (!Assets.exists(path))
    {
        trace("Saxe Countdown: Sound not found: " + path);
        return;
    }

    try
    {
        FlxG.sound.play(path);
    }
    catch (e:Dynamic)
    {
        trace("Saxe Countdown sound error: " + e);
    }
}

function finishCountdown():Void
{
    countdownActive = false;

    if (countdownTimer != null)
    {
        countdownTimer.cancel();
        countdownTimer = null;
    }

    if (countdownSprite != null)
    {
        FlxTween.cancelTweensOf(countdownSprite);
        FlxTween.cancelTweensOf(countdownSprite.scale);

        remove(countdownSprite, true);
        countdownSprite.destroy();
        countdownSprite = null;
    }

    Conductor.songPosition = 0;
    Conductor.lastSongPos = 0;

    startedCountdown = true;
    generatedMusic = true;

    var musicPath:String =
        "assets/data/songs/" +
        Song.formatToSongPath(SONG.song) + ".ogg";

    try
    {
        FlxG.sound.playMusic(musicPath, 1, false);
    }
    catch (e:Dynamic)
    {
        trace("Saxe: Could not load song: " + musicPath);
        trace(e);
    }
}

    
function cameraBeat():Void
{
    if (!cameraBeatEnabled || camGame == null || camHUD == null)
        return;

    camGame.zoom += cameraBeatZoom;
    camHUD.zoom += hudBeatZoom;
}

function updateCameraBeat(elapsed:Float):Void
{
    if (!cameraBeatEnabled || camGame == null || camHUD == null)
        return;

    camGame.zoom = FlxMath.lerp(
        camGame.zoom,
        defaultCamZoom,
        1 - Math.exp(-5 * elapsed)
    );

    camHUD.zoom = FlxMath.lerp(
        camHUD.zoom,
        defaultHudZoom,
        1 - Math.exp(-5 * elapsed)
    );
}

 
    function createHealthBar():Void
{
    var barWidth:Int = Std.int(FlxG.width * 0.6);
    var barHeight:Int = 20;
    var barX:Float = (FlxG.width - barWidth) / 2;
    var barY:Float = FlxG.height - 70;

    healthBar = new FlxBar(
        barX,
        barY,
        FlxBarFillDirection.LEFT_TO_RIGHT,
        barWidth,
        barHeight,
        this,
        "health",
        0,
        2
    );

    healthBar.createFilledBar(
        FlxColor.RED,
        FlxColor.LIME
    );

    healthBar.cameras = [camHUD];
    healthBar.scrollFactor.set(0, 0);

    add(healthBar);
}

    /*function createHealthIcons():Void
{
    iconP1 = new FlxSprite();
    iconP2 = new FlxSprite();

    var player:String = SONG.player1;
    var opponent:String = SONG.player2;

    if (player == null || player.length == 0)
        player = "bf";

    if (opponent == null || opponent.length == 0)
        opponent = "dad";

    loadHealthIcon(iconP1, player, true);
    loadHealthIcon(iconP2, opponent, false);

    iconP1.setGraphicSize(150);
    iconP2.setGraphicSize(150);

    iconP1.updateHitbox();
    iconP2.updateHitbox();

    iconP1BaseScale = iconP1.scale.x;
    iconP2BaseScale = iconP2.scale.x;

    iconP1.y = healthBar.y - iconP1.height / 2;
    iconP2.y = healthBar.y - iconP2.height / 2;

    iconP1.cameras = [camHUD];
    iconP2.cameras = [camHUD];

    iconP1.scrollFactor.set(0, 0);
    iconP2.scrollFactor.set(0, 0);

    add(iconP1);
    add(iconP2);
}*/

/*function loadHealthIcon(
    icon:FlxSprite,
    character:String,
    isPlayer:Bool
):Void
{
    var path:String =
        "assets/images/icons/icon-" + character + ".png";

    if (!Assets.exists(path))
        path = "assets/images/icons/" + character + ".png";

    if (!Assets.exists(path))
        path = "assets/images/icons/icon-face.png";

    if (!Assets.exists(path))
    {
        trace("Saxe: Health icon not found: " + character);
        return;
    }

    var bitmap = Assets.getBitmapData(path);

    var frameWidth:Int = Std.int(bitmap.width / 2);
    var frameHeight:Int = bitmap.height;

    icon.loadGraphic(
        bitmap,
        true,
        frameWidth,
        frameHeight
    );

    icon.animation.add(
        character,
        [0, 1],
        0,
        false,
        isPlayer
    );

    icon.animation.play(character);

    icon.antialiasing = !character.endsWith("-pixel");

    if (isPlayer)
        iconP1Character = character;
    else
        iconP2Character = character;
}*/

/*function loadHealthIcon(
    icon:FlxSprite,
    character:String,
    isPlayer:Bool
):Void
{
    var path:String =
        "assets/images/icons/icon-" + character + ".png";

    if (!Assets.exists(path))
        path = "assets/images/icons/" + character + ".png";

    if (!Assets.exists(path))
        path = "assets/images/icons/icon-face.png";

    if (!Assets.exists(path))
    {
        trace("Saxe: Health icon not found: " + character);
        return;
    }

    var bitmap = Assets.getBitmapData(path);

    icon.loadGraphic(
        bitmap,
        true,
        Std.int(bitmap.width / 2),
        bitmap.height
    );

    icon.animation.add(
        character,
        [0, 1],
        0,
        false,
        isPlayer
    );

    icon.animation.play(character);

    icon.flipX = isPlayer;
    icon.antialiasing = true;

    if (isPlayer)
        iconP1Character = character;
    else
        iconP2Character = character;
}
    
public function changeHealthIcon(
    character:String,
    isPlayer:Bool
):Void
{
    if (isPlayer)
    {
        iconP1Character = character;
        loadHealthIcon(iconP1, character, true);
    }
    else
    {
        iconP2Character = character;
        loadHealthIcon(iconP2, character, false);
    }

    if (iconP1 != null)
    {
        iconP1.setGraphicSize(75, 75);
        iconP1.updateHitbox();
    }

    if (iconP2 != null)
    {
        iconP2.setGraphicSize(75, 75);
        iconP2.updateHitbox();
    }
}*/

   /* function beatHit():Void
{
    if (iconP1 != null)
    {
        FlxTween.cancelTweensOf(iconP1.scale);

        iconP1.scale.set(
            iconP1BaseScale * 1.2,
            iconP1BaseScale * 1.2
        );

        FlxTween.tween(
            iconP1.scale,
            {
                x: iconP1BaseScale,
                y: iconP1BaseScale
            },
            0.2,
            {ease: FlxEase.quadOut}
        );
    }

    if (iconP2 != null)
    {
        FlxTween.cancelTweensOf(iconP2.scale);

        iconP2.scale.set(
            iconP2BaseScale * 1.2,
            iconP2BaseScale * 1.2
        );

        FlxTween.tween(
            iconP2.scale,
            {
                x: iconP2BaseScale,
                y: iconP2BaseScale
            },
            0.2,
            {ease: FlxEase.quadOut}
        );
    }
}*/

/*function updateHealthIcons():Void
{
    if (healthBar == null || iconP1 == null || iconP2 == null)
        return;

    health = FlxMath.bound(health, 0, 2);

    iconP1.setGraphicSize(
        Std.int(FlxMath.lerp(150, iconP1.width, 0.50))
    );

    iconP2.setGraphicSize(
        Std.int(FlxMath.lerp(150, iconP2.width, 0.50))
    );

    iconP1.updateHitbox();
    iconP2.updateHitbox();

    var iconOffset:Int = 26;*/

   /* var healthPercent:Float = FlxMath.remapToRange(
        healthBar.percent,
        0,
        100,
        100,
        0
    ) * 0.01;*/

 /*   iconP1.x = healthBar.x +
        (healthBar.width * healthPercent) - iconOffset;

    iconP2.x = healthBar.x +
        (healthBar.width * healthPercent) -
        (iconP2.width - iconOffset);

    iconP1.y = healthBar.y - iconP1.height / 2;
    iconP2.y = healthBar.y - iconP2.height / 2;

    if (iconP1.animation.curAnim != null)
    {
        iconP1.animation.curAnim.curFrame =
            healthBar.percent < 20 ? 1 : 0;
    }

    if (iconP2.animation.curAnim != null)
    {
        iconP2.animation.curAnim.curFrame =
            healthBar.percent > 80 ? 1 : 0;
    }*/
/*}*/


#if mobile
function createMobileArrows():Void
{
    var laneWidth:Float = FlxG.width / 4;

    for (i in 0...4)
    {
        var button = new FlxButton(i * laneWidth, 0);

        var width:Int = Std.int(
            Math.ceil(i == 3 ? FlxG.width - i * laneWidth : laneWidth)
        );

        button.makeGraphic(
            width,
            FlxG.height,
            mobileColors[i]
        );

        button.alpha = 0.30;
        button.scrollFactor.set(0, 0);
        button.cameras = [camOther];
        button.allowSwiping = false;

        mobileButtons.push(button);
        add(button);
    }
}
#end

#if mobile
function updateMobileArrows():Void
{
    for (i in 0...mobileButtons.length)
    {
        var button = mobileButtons[i];

        if (button.justPressed)
        {
            pressLane(i);
            playReceptorAnimation(i, "pressed");
        }

        if (button.pressed)
        {
            holdLane(i);
            button.alpha = 0.25;
        }
        else
        {
            button.alpha = 0.15;
        }

        if (button.justReleased)
        {
            playReceptorAnimation(i, "static");
        }
    }
}
#end
    
function createCharacters():Void
{
    var player:String = SONG.player1;
    var opponent:String = SONG.player2;
    var girlfriend:String = SONG.gfVersion;

    if (player == null || player.length == 0)
        player = "bf";

    if (opponent == null || opponent.length == 0)
        opponent = "dad";

    if (girlfriend == null || girlfriend.length == 0)
        girlfriend = "gf";

    gf = new Character(
        stageManager.girlfriendPosition.x,
        stageManager.girlfriendPosition.y,
        girlfriend,
        false
    );

    dad = new Character(
        stageManager.opponentPosition.x,
        stageManager.opponentPosition.y,
        opponent,
        false
    );

    boyfriend = new Character(
        stageManager.boyfriendPosition.x,
        stageManager.boyfriendPosition.y,
        player,
        true
    );

    gf.cameras = [camGame];
    dad.cameras = [camGame];
    boyfriend.cameras = [camGame];

    add(gf);
    add(dad);
    add(boyfriend);

    boyfriend.flipX = false;

    if (SONG.song.toLowerCase() == "tutorial"){remove(dad, true);}

    trace("Saxe Characters: Successfully loaded!");
    trace("Boyfriend: " + player);
    trace("Opponent: " + opponent);
    trace("Girlfriend: " + girlfriend);
}

    function playCharacterSing(character:Character, lane:Int):Void
   {
    if (character == null)
        return;

    if (lane < 0 || lane >= singAnimations.length)
        return;

    character.playAnim(singAnimations[lane], true);
   }

    function createGroups():Void
    {
        notes = new SaxeNoteGroup();
        notes.active = false;
        add(notes);
    }

    function getNoteSpawnLimit(total:Int):Float
{
    var now = Conductor.songPosition;
    var limit = now + spawnTime;
    var minimumLimit = Math.min(limit, now + MIN_SPAWN_LOOKAHEAD);
    var availableSlots = MAX_ACTIVE_NOTES_BEFORE_SPAWN_THROTTLE - notes.members.length;

    if (availableSlots <= 0)
        return minimumLimit;

    var limitingIndex = chartNoteIndex + availableSlots;
    if (limitingIndex < total)
        limit = Math.min(limit, SONG.notes.timeAt(limitingIndex));

    return Math.max(limit, minimumLimit);
}

    
function createReceptors():Void
{
    strumLineNotes = new FlxTypedGroup<StrumNote>();
    opponentStrums = new FlxTypedGroup<StrumNote>();
    playerStrums = new FlxTypedGroup<StrumNote>();

    var laneWidth = Note.swagWidth;
    var totalWidth = laneWidth * 4;

    var opponentX = (FlxG.width * 0.25) - totalWidth / 2;
    var playerX = (FlxG.width * 0.75) - totalWidth / 2;

    for (i in 0...4)
    {
        var opponent = new StrumNote(
            opponentX + laneWidth * i,
            receptorY,
            i,
            0
        );

        var player = new StrumNote(
            playerX + laneWidth * i,
            receptorY,
            i,
            1
        );

        opponent.cameras = [camHUD];
        player.cameras = [camHUD];

        opponentStrums.add(opponent);
        playerStrums.add(player);

        strumLineNotes.add(opponent);
        strumLineNotes.add(player);
    }

    add(strumLineNotes);
}
    

public function moveCameraToCharacter(character:Character):Void
{
    if (
        !cameraEnabled ||
        character == null ||
        camFollow == null
    )
        return;

    var midpoint = character.getMidpoint();

    var offsetX:Float = character.cameraPosition.x;
    var offsetY:Float = character.cameraPosition.y;

    if (character.isPlayer)
        offsetX = -offsetX;

    camFollow.set(
        midpoint.x + offsetX,
        midpoint.y + offsetY
    );

    midpoint.put();
}

public function updateCameraFollow(elapsed:Float):Void
{
    if (
        !cameraEnabled ||
        camFollow == null ||
        camFollowPos == null ||
        camGame == null
    )
        return;

    var lerpAmount:Float = 1 - Math.exp(-cameraLerp * elapsed);

    camFollowPos.x = FlxMath.lerp(
        camFollowPos.x,
        camFollow.x,
        lerpAmount
    );

    camFollowPos.y = FlxMath.lerp(
        camFollowPos.y,
        camFollow.y,
        lerpAmount
    );

    var zoom:Float = camGame.zoom;

    if (zoom <= 0)
        zoom = 1;

    camGame.scroll.set(
        camFollowPos.x - camGame.width / (2 * zoom),
        camFollowPos.y - camGame.height / (2 * zoom)
    );
}

    public function createCameras():Void
  {
    camGame = new FlxCamera();
    camHUD = new FlxCamera();
    camOther = new FlxCamera();

    camGame.bgColor = FlxColor.BLACK;
    camHUD.bgColor = FlxColor.TRANSPARENT;
    camOther.bgColor = FlxColor.TRANSPARENT;

    FlxG.cameras.reset(camGame);

    FlxG.cameras.add(camHUD, false);
    FlxG.cameras.add(camOther, false);

    camGame.zoom = 1;

    camHUD.zoom = 1;
    camOther.zoom = 1;

    FlxG.camera = camGame;
  }

    
function generateSong():Void
{
    chartNoteIndex = 0;
    unspawnIndex = 0;

    unspawnNotes = [];
    activeSustains = [];
    
    if (SONG.notes == null)
        return;

    trace(
        "Saxe: Chart prepared with " +
        SONG.notes.length +
        " chart notes."
    );
}

                    
function spawnSustainNotes(limit:Float):Void
{
    if (Conductor.stepCrochet <= 0)
        return;

    var i = activeSustains.length - 1;

    while (i >= 0)
    {
        var sustainData = activeSustains[i];

        while (
            sustainData.nextTime <= sustainData.endTime
            && sustainData.nextTime < limit
        )
        {
            var sustain = new Note(
                sustainData.nextTime,
                sustainData.lane,
                sustainData.previous,
                true,
                sustainData.mustPress
            );

            sustain.noteType = sustainData.noteType;
            sustain.parent = sustainData.head;

            var receptor = getReceptor(
                sustainData.mustPress,
                sustainData.lane
            );

            if (receptor != null)
            {
                sustain.x = receptor.x +
                    (receptor.width - sustain.width) / 2;
            }

            sustain.cameras = [camHUD];

            addActiveNote(sustain);

            if (sustainData.previous != sustainData.head)
            {
                sustainData.previous.prevNote = null;
                sustainData.previous.nextNote = null;
            }

            sustainData.previous = sustain;

            sustainData.nextTime += Conductor.stepCrochet;
        }

        if (sustainData.nextTime > sustainData.endTime)
            activeSustains.splice(i, 1);

        i--;
    }
}


    function createHUD():Void
    {
        songTxt = new FlxText(
            10,
            10,
            FlxG.width - 20,
            SONG.song,
            24
        );

        songTxt.setFormat(
            null,
            24,
            FlxColor.WHITE,
            CENTER
        );

        add(songTxt);

        scoreTxt = new FlxText(
            10,
            45,
            FlxG.width - 20,
            "",
            18
        );

        scoreTxt.setFormat(
            null,
            18,
            FlxColor.WHITE,
            CENTER
        );

        add(scoreTxt);

        healthTxt = new FlxText(
            10,
            75,
            FlxG.width - 20,
            "",
            18
        );

        healthTxt.setFormat(
            null,
            18,
            FlxColor.WHITE,
            CENTER
        );

        add(healthTxt);

        healthTxt.cameras = [camHUD];
        scoreTxt.cameras = [camHUD];
        songTxt.cameras = [camHUD];

        createHealthBar();

        #if mobile
createMobileArrows();
#end
    }

    function getReceptor(player:Bool, lane:Int):StrumNote
    {
        var group = player ? playerStrums : opponentStrums;

        if (lane < 0 || lane >= group.members.length)
            return null;

        return group.members[lane];
    }

    inline function laneIndex(note:Note):Int
    {
        return note.noteData + (note.mustPress ? 0 : 4);
    }

    function addActiveNote(note:Note):Void
    {
        notes.add(note);
        activeNotesByLane[laneIndex(note)].push(note);
    }

    function clearActiveNoteLanes():Void
    {
        for (lane in 0...activeNotesByLane.length)
            activeNotesByLane[lane] = [];
    }

    
function spawnNotes():Void
{
    if (SONG == null || SONG.notes == null)
        return;

    var limit = getNoteSpawnLimit(SONG.notes.length);
    var total = SONG.notes.length;

    while (chartNoteIndex < total)
    {
        var noteIndex = chartNoteIndex;
        var noteTime = SONG.notes.timeAt(noteIndex);

        if (noteTime >= limit)
            break;

        chartNoteIndex++;

        var noteLane = SONG.notes.laneAt(noteIndex);
        var mustPress = SONG.notes.mustPressAt(noteIndex);
        var sustainLength = SONG.notes.sustainAt(noteIndex);
        var noteType = SONG.notes.typeAt(noteIndex);

        var head = new Note(
            noteTime,
            noteLane,
            null,
            false,
            mustPress
        );

        head.noteType = noteType;
        head.sustainLength = sustainLength;

        var receptor = getReceptor(
            mustPress,
            noteLane
        );

        if (receptor != null)
        {
            head.x = receptor.x +
                (receptor.width - head.width) / 2;
        }

        head.cameras = [camHUD];

        addActiveNote(head);

        if (
            sustainLength > 0
            && Conductor.stepCrochet > 0
        )
        {
            activeSustains.push({
                head: head,
                previous: head,
                nextTime: noteTime + Conductor.stepCrochet,
                endTime: noteTime + sustainLength,
                lane: noteLane,
                mustPress: mustPress,
                noteType: noteType
            });
        }
    }

    spawnSustainNotes(limit);
}


    function updateNotePositions(elapsed:Float):Void
{
    notes.beginRender();
    var renderCount = 0;

    for (note in notes.members)
    {
        if (note == null || !note.exists)
            continue;

        note.update(elapsed);

        var receptor = getReceptor(note.mustPress, note.noteData);
        if (receptor == null)
            continue;

        var distance = (
            note.strumTime - Conductor.songPosition
        ) * scrollSpeed * songSpeed;
        distance = Math.max(0, distance);

        if (downScroll)
            note.y = receptor.y + distance;
        else
            note.y = receptor.y - distance;

        note.x = receptor.x + (receptor.width - note.width) / 2;

        if (
            renderCount < MAX_RENDERED_NOTES_PER_FRAME
            && note.y + note.height >= -128
            && note.y <= FlxG.height + 128
        )
        {
            notes.addRender(note);
            renderCount++;
        }
    }
}
                    
    function updateBPM():Void
    {
        var change = Conductor.getBPMFromSeconds(
            Conductor.songPosition
        );

        if (Conductor.bpm != change.bpm)
            Conductor.changeBPM(change.bpm);
    }

    function updateInputs():Void
    {
        if (!generatedMusic || !startedCountdown)
            return;

        if (cpuControlled)
            return;

        for (lane in 0...4)
        {
            if (keyJustPressed(lane))
            {
                pressLane(lane);
                playReceptorAnimation(lane, "confirm");
            }

            if (keyJustReleased(lane))
                playReceptorAnimation(lane, "static");

            if (keyPressed(lane))
                holdLane(lane);
        }
    }

    function keyJustPressed(lane:Int):Bool
    {
        return FlxG.keys.checkStatus(
            laneKeys[lane],
            JUST_PRESSED
        ) || FlxG.keys.checkStatus(
            alternateKeys[lane],
            JUST_PRESSED
        );
    }

    function keyPressed(lane:Int):Bool
    {
        return FlxG.keys.checkStatus(
            laneKeys[lane],
            PRESSED
        ) || FlxG.keys.checkStatus(
            alternateKeys[lane],
            PRESSED
        );
    }

    function keyJustReleased(lane:Int):Bool
    {
        return FlxG.keys.checkStatus(
            laneKeys[lane],
            JUST_RELEASED
        ) || FlxG.keys.checkStatus(
            alternateKeys[lane],
            JUST_RELEASED
        );
    }

    function playReceptorAnimation(
        lane:Int,
        anim:String
    ):Void
    {
        var receptor = getReceptor(true, lane);

        if (receptor == null)
            return;

        receptor.playAnim(anim);

        if (anim == "confirm")
            receptor.resetAnim = 0.15;
    }

    function pressLane(lane:Int):Void
    {
        var closest:Note = null;
        var closestDistance:Float = Math.POSITIVE_INFINITY;

        for (note in activeNotesByLane[lane])
        {
            if (
                note == null
                || !note.exists
                || !note.mustPress
                || note.noteData != lane
                || note.isSustainNote
                || note.wasGoodHit
                || note.tooLate
            )
                continue;

            if (!note.canBeHit)
                continue;

            var difference = Math.abs(
                note.strumTime - Conductor.songPosition
            );

            if (difference < closestDistance)
            {
                closestDistance = difference;
                closest = note;
            }
        }

        if (closest != null)
        {
            goodNoteHit(closest);
        }
    }

    function holdLane(lane:Int):Void
    {
        var laneNotes = activeNotesByLane[lane];
        var i = laneNotes.length - 1;

        while (i >= 0)
        {
            var note = laneNotes[i];

            if (
                note == null
                || !note.exists
                || !note.mustPress
                || !note.isSustainNote
                || note.noteData != lane
                || note.wasGoodHit
                || note.tooLate
                || !note.canBeHit
            )
            {
                i--;
                continue;
            }

            goodNoteHit(note);
            i--;
        }
    }

    function updateActiveNoteGameplay():Void
    {
        var i = notes.members.length - 1;

        while (i >= 0)
        {
            var note = notes.members[i];

            if (note != null && note.exists)
            {
                if (!note.mustPress && !note.hitByOpponent &&
                    note.strumTime <= Conductor.songPosition)
                    opponentNoteHit(note);
                else if (note.mustPress && !note.isSustainNote &&
                    !note.wasGoodHit && note.tooLate)
                    noteMiss(note);
            }

            i--;
        }
    }

    function goodNoteHit(note:Note):Void
    {
        if (note.wasGoodHit)
            return;

        if (note.hitCausesMiss)
        {
            noteMiss(note);
            removeNote(note);
            return;
        }

        note.wasGoodHit = true;

        if (!note.isSustainNote)
    {
    playCharacterSing(boyfriend, note.noteData);
    moveCameraToCharacter(boyfriend);
   }

        if (!note.isSustainNote)
        {
            combo++;
            songScore += 350;
            songScore = Std.int(Math.max(0, songScore));

            var difference = Math.abs(
                note.strumTime - Conductor.songPosition
            );

            if (difference <= 45)
                sicks++;
            else if (difference <= 90)
                goods++;
            else if (difference <= 135)
                bads++;
            else
                shits++;
        }

        health += note.hitHealth;
        health = Math.min(2, health);

        if (!note.isSustainNote)
            removeNote(note);
        else
            removeNote(note);
    }

    function opponentNoteHit(note:Note):Void
    {
        if (note.hitByOpponent)
            return;

        note.hitByOpponent = true;
        note.wasGoodHit = true;

        if (!note.isSustainNote)
   {
    if (SONG.song.toLowerCase() == "tutorial")
    moveCameraToCharacter(gf);
else
    playCharacterSing(dad, note.noteData);
    moveCameraToCharacter(dad);

}

        if (!note.isSustainNote)
            removeNote(note);
        else
            removeNote(note);
    }

function updateBoyfriendDance(elapsed:Float):Void
{
    if (
        boyfriend == null ||
        boyfriend.animation.curAnim == null
    )
        return;

    if (StringTools.startsWith(
        boyfriend.animation.curAnim.name,
        "sing"
    ))
    {
        if (boyfriend.holdTimer >= boyfriend.singDuration)
        {
            boyfriend.holdTimer = 0;
            boyfriend.dance();
        }
    }
}

function updateCharactersBeat():Void
{
    if (Conductor.stepCrochet <= 0)
        return;

    var beatLength = Conductor.stepCrochet * 4;

    curBeat = Std.int(
        Math.floor(Conductor.songPosition / beatLength)
    );

    if (curBeat == lastBeat)
        return;

    lastBeat = curBeat;

    if (sxc != null && startedCountdown)
        sxc.call("onBeatHit");

    cameraBeat();

    #if EROTJENAKAISBDEKRVEISMAUAGDODBSOSSOSBODDM
    beatHit();
    #end

    if (
        gf != null &&
        (gf.animation.curAnim == null ||
        !StringTools.startsWith(gf.animation.curAnim.name, "sing"))
    )
        gf.dance();

    if (
        dad != null &&
        (dad.animation.curAnim == null ||
        !StringTools.startsWith(dad.animation.curAnim.name, "sing"))
    )
        dad.dance();

    if (
        boyfriend != null &&
        (boyfriend.animation.curAnim == null ||
        !StringTools.startsWith(boyfriend.animation.curAnim.name, "sing"))
    )
        boyfriend.dance();
}
    function noteMiss(note:Note):Void
    {
        if (note.wasGoodHit)
            return;

        note.wasGoodHit = true;

        combo = 0;
        songMisses++;
        songScore -= 10;

        health -= note.missHealth;
        health = Math.max(0, health);

        removeNote(note);
    }

    function removeNote(note:Note):Void
    {
        activeNotesByLane[laneIndex(note)].remove(note);
        notes.remove(note, true);
        note.prevNote = null;
        note.nextNote = null;
        note.parent = null;
        note.destroy();
    }

    function updateHUD():Void
{
    health = FlxMath.bound(health, 0, 2);

    scoreTxt.text =
        "Score: " + songScore +
        " | Combo: " + combo +
        " | Misses: " + songMisses;

    healthTxt.text =
        "Health: " + Math.round(health * 50) + "%";

    //updateHealthIcons();
}

    function checkGameOver():Void
{
    if (health <= 0 && !endingSong)
    {
        health = 0;
        endingSong = true;

        if (FlxG.sound.music != null)
            FlxG.sound.music.stop();

        notes.clear();
        clearActiveNoteLanes();
        unspawnNotes = [];

        activeSustains = [];
        chartNoteIndex = SONG.notes.length;
        unspawnIndex = 0;

        FlxG.switchState(
            () -> new characters.GameOverState(
                boyfriend.x,
                boyfriend.y,
                SONG.player1
            )
        );
    }
}

    function checkSongEnd():Void
{
    if (endingSong)
        return;

    var music = FlxG.sound.music;

    if (music == null || music.length <= 0)
        return;

    if (music.playing && music.time < music.length - 100)
        return;

    endingSong = true;

    music.stop();
    FlxG.sound.music = null;

    notes.clear();
    clearActiveNoteLanes();
    unspawnNotes = [];
    activeSustains = [];

    chartNoteIndex = 0;
    unspawnIndex = 0;

    FlxG.switchState(
        () -> new states.FreeplayState()
    );
}
    override public function update(elapsed:Float):Void
{
    if (
        FlxG.sound.music != null
        && generatedMusic
        && !endingSong
    )
    {
        Conductor.lastSongPos = Conductor.songPosition;
        Conductor.songPosition = FlxG.sound.music.time;
    }

    updateBPM();

    super.update(elapsed);

    // ESC can cancel the countdown.
    if (FlxG.keys.justPressed.ESCAPE)
    {
        if (FlxG.sound.music != null)
            FlxG.sound.music.stop();

        if (countdownTimer != null)
        {
            countdownTimer.cancel();
            countdownTimer = null;
        }

        FlxG.switchState(() -> new MainMenuState());
        return;
    }

    // Wait until the countdown finishes.
    if (countdownActive)
    {
        updateCameraFollow(elapsed);
        return;
    }

    if (sxc != null)
        sxc.call("onUpdate", [SXCValue.VNumber(elapsed)]);

    updateCameraBeat(elapsed);
    updateCameraFollow(elapsed);

    updateCharactersBeat();
    updateSXCStep();
    updateBoyfriendDance(elapsed);

    if (endingSong)
        return;

    spawnNotes();
    updateNotePositions(elapsed);
    updateInputs();

    #if mobile
    updateMobileArrows();
    #end

    updateActiveNoteGameplay();
    updateHUD();
    updateBotplayNotes();
    checkGameOver();
    checkSongEnd();

    if (eventLoader != null && startedCountdown && !endingSong)
    eventLoader.update(Conductor.songPosition);
}

    function updateSXCStep():Void
{
    if (
        sxc == null ||
        !startedCountdown ||
        Conductor.stepCrochet <= 0
    )
        return;

    var currentStep:Int = Std.int(
        Math.floor(Conductor.songPosition / Conductor.stepCrochet)
    );

    if (currentStep == lastStep)
        return;

    lastStep = currentStep;

    sxc.call(
        "onStepHit",
        [SXCValue.VNumber(currentStep)]
    );
}

    override public function destroy():Void
   {
    if (stageManager != null)
    {
        stageManager.destroy();
        stageManager = null;
    }

    if (instance == this)
        instance = null;

    boyfriend = null;
    dad = null;
    gf = null;

    if (camFollow != null)
{
    camFollow.put();
    camFollow = null;
}

if (camFollowPos != null)
{
    camFollowPos.put();
    camFollowPos = null;
}
    camGame = null;
    camHUD = null;

       
    camOther = null;

    sxc = null;

       if (countdownTimer != null)
{
    countdownTimer.cancel();
    countdownTimer = null;
}

if (countdownSprite != null)
{
    FlxTween.cancelTweensOf(countdownSprite);
    FlxTween.cancelTweensOf(countdownSprite.scale);

    countdownSprite.destroy();
    countdownSprite = null;
}
       if (eventLoader != null)
{
    eventLoader.destroy();
    eventLoader = null;
}

    clearActiveNoteLanes();
    super.destroy();
   }
}
