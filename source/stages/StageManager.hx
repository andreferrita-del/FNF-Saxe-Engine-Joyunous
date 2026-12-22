
package stages;

import flixel.FlxBasic;
import flixel.FlxState;
import flixel.FlxSprite;
import flixel.system.FlxAssets.FlxShader;
import haxe.Json;
import openfl.utils.Assets;

using StringTools;

typedef StagePosition =
{
    var x:Float;
    var y:Float;
}

typedef StageShaderData =
{
    @:optional var name:String;
    @:optional var values:Dynamic;
}

typedef StageObjectData =
{
    var name:String;
    var image:String;
    var x:Float;
    var y:Float;
    var scrollX:Float;
    var scrollY:Float;
    var scale:Float;

    @:optional var antialiasing:Bool;
    @:optional var shaders:Array<StageShaderData>;
}

typedef StageCharacterData =
{
    var x:Float;
    var y:Float;
}

typedef StageConfig =
{
    var name:String;
    var cameraZoom:Float;
    var background:String;
    var objects:Array<StageObjectData>;

    var boyfriend:StageCharacterData;
    var opponent:StageCharacterData;
    var girlfriend:StageCharacterData;
}

typedef StageShaderRuntime =
{
    var objectName:String;
    var shaderName:String;
    var shader:FlxShader;
}

class StageManager extends FlxBasic
{
    public var state:FlxState;

    public var stageName:String = "stage";
    public var cameraZoom:Float = 1.0;

    public var boyfriendPosition:StagePosition;
    public var opponentPosition:StagePosition;
    public var girlfriendPosition:StagePosition;

    public var sprites:Array<FlxSprite> = [];
    public var shaders:Array<StageShaderRuntime> = [];

    public var config:StageConfig;

    public function new(state:FlxState)
    {
        super();

        this.state = state;

        resetPositions();
    }

    function resetPositions():Void
    {
        boyfriendPosition = {x: 770, y: 100};
        opponentPosition = {x: 100, y: 100};
        girlfriendPosition = {x: 400, y: 130};
    }

    public function loadStage(name:String):Void
    {
        clearStage();

        config = null;
        cameraZoom = 1.0;
        resetPositions();

        stageName = name == null || name.trim() == ""
            ? "stage"
            : name.trim();

        var path:String =
            "assets/stages/" + stageName + "/stage.json";

        if (!Assets.exists(path))
        {
            trace("Saxe Stage: Stage not found: " + path);
            loadDefaultStage();
            return;
        }

        try
        {
            var raw:Dynamic = Json.parse(Assets.getText(path));

            if (raw == null)
                throw "Invalid stage JSON.";

            config = cast raw;

            cameraZoom = getFloat(raw, "cameraZoom", 1.0);

            if (cameraZoom <= 0)
                cameraZoom = 1.0;

            boyfriendPosition = readPosition(
                Reflect.field(raw, "boyfriend"),
                boyfriendPosition
            );

            opponentPosition = readPosition(
                Reflect.field(raw, "opponent"),
                opponentPosition
            );

            girlfriendPosition = readPosition(
                Reflect.field(raw, "girlfriend"),
                girlfriendPosition
            );

            var objects:Dynamic = Reflect.field(raw, "objects");

            if (objects != null && Std.isOfType(objects, Array))
            {
                for (objectData in (cast objects:Array<Dynamic>))
                {
                    addStageObject(objectData);
                }
            }

            trace(
                "Saxe Stage: Loaded " +
                stageName +
                " | Zoom: " +
                cameraZoom
            );
        }
        catch (e:Dynamic)
        {
            trace("Saxe Stage Error: " + e);

            clearStage();
            loadDefaultStage();
        }
    }

    function readPosition(
        data:Dynamic,
        fallback:StagePosition
    ):StagePosition
    {
        if (data == null)
            return {
                x: fallback.x,
                y: fallback.y
            };

        return {
            x: getFloat(data, "x", fallback.x),
            y: getFloat(data, "y", fallback.y)
        };
    }

    function getFloat(
        data:Dynamic,
        field:String,
        fallback:Float
    ):Float
    {
        if (data == null || !Reflect.hasField(data, field))
            return fallback;

        var value:Dynamic = Reflect.field(data, field);

        if (value == null)
            return fallback;

        var result:Float = Std.parseFloat(Std.string(value));

        return Math.isFinite(result) ? result : fallback;
    }

    function getString(
        data:Dynamic,
        field:String,
        fallback:String
    ):String
    {
        if (data == null || !Reflect.hasField(data, field))
            return fallback;

        var value:Dynamic = Reflect.field(data, field);

        return value == null ? fallback : Std.string(value);
    }

    function getBool(
        data:Dynamic,
        field:String,
        fallback:Bool
    ):Bool
    {
        if (data == null || !Reflect.hasField(data, field))
            return fallback;

        var value:Dynamic = Reflect.field(data, field);

        if (value == null)
            return fallback;

        if (Std.isOfType(value, Bool))
            return cast value;

        return Std.string(value).toLowerCase() == "true";
    }

    function addStageObject(data:Dynamic):Void
    {
        if (data == null || state == null)
            return;

        var objectName:String =
            getString(data, "name", "object");

        var image:String =
            getString(data, "image", "");

        if (image == "")
            return;

        var imagePath:String =
            "assets/stages/" +
            stageName +
            "/" +
            image +
            ".png";

        if (!Assets.exists(imagePath))
        {
            trace("Saxe Stage: Image not found: " + imagePath);
            return;
        }

        var sprite = new FlxSprite(
            getFloat(data, "x", 0),
            getFloat(data, "y", 0)
        );

        try
        {
            sprite.loadGraphic(imagePath);
        }
        catch (e:Dynamic)
        {
            trace("Saxe Stage: Failed to load " + imagePath);
            sprite.destroy();
            return;
        }

        sprite.scrollFactor.set(
            getFloat(data, "scrollX", 1),
            getFloat(data, "scrollY", 1)
        );

        var objectScale:Float =
            getFloat(data, "scale", 1.0);

        if (objectScale <= 0)
            objectScale = 1.0;

        sprite.scale.set(objectScale, objectScale);
        sprite.updateHitbox();

        sprite.antialiasing =
            getBool(data, "antialiasing", true);

        state.add(sprite);
        sprites.push(sprite);

        var shaderData:Dynamic =
            Reflect.field(data, "shaders");

        if (
            shaderData != null &&
            Std.isOfType(shaderData, Array)
        )
        {
            loadObjectShaders(
                objectName,
                sprite,
                cast shaderData
            );
        }
    }

    function loadObjectShaders(
        objectName:String,
        sprite:FlxSprite,
        shaderList:Array<Dynamic>
    ):Void
    {
        for (shaderData in shaderList)
        {
            if (shaderData == null)
                continue;

            var shaderName:String =
                getString(shaderData, "name", "");

            var shader:FlxShader = null;

            switch (shaderName)
            {
                case "GlitchShader":
                    shader = new GlitchShader();

                case "FlagEffect":
                    shader = new FlagEffect();

                default:
                    trace(
                        "Saxe Stage: Unknown shader: " +
                        shaderName
                    );
            }

            if (shader == null)
                continue;

            // Aceita parâmetros diretamente no shader.
            applyShaderValues(shader, shaderData);

            // Também aceita parâmetros dentro de "values".
            var values:Dynamic =
                Reflect.field(shaderData, "values");

            if (values != null)
                applyShaderValues(shader, values);

            // FlxSprite possui apenas um shader ativo por vez.
            if (sprite.shader != null)
            {
                trace(
                    "Saxe Stage: Multiple shaders on object '" +
                    objectName +
                    "'. The last shader replaces the previous one."
                );
            }

            sprite.shader = shader;

            shaders.push({
                objectName: objectName,
                shaderName: shaderName,
                shader: shader
            });
        }
    }

    function applyShaderValues(
        shader:FlxShader,
        values:Dynamic
    ):Void
    {
        if (values == null)
            return;

        if (Std.isOfType(shader, GlitchShader))
        {
            var glitch:GlitchShader = cast shader;

            if (Reflect.hasField(values, "uSpeed"))
                glitch.setSpeed(
                    getFloat(values, "uSpeed", 0.3)
                );

            if (Reflect.hasField(values, "uFrequency"))
                glitch.setFrequency(
                    getFloat(values, "uFrequency", 5.0)
                );

            if (Reflect.hasField(values, "uWaveAmplitude"))
                glitch.setWaveAmplitude(
                    getFloat(values, "uWaveAmplitude", 0.1)
                );
        }
        else if (Std.isOfType(shader, FlagEffect))
        {
            var flag:FlagEffect = cast shader;

            if (Reflect.hasField(values, "uSpeed"))
                flag.setSpeed(
                    getFloat(values, "uSpeed", 2.0)
                );

            if (Reflect.hasField(values, "uFrequency"))
                flag.setFrequency(
                    getFloat(values, "uFrequency", 10.0)
                );

            if (Reflect.hasField(values, "uWaveAmplitude"))
                flag.setWaveAmplitude(
                    getFloat(values, "uWaveAmplitude", 0.02)
                );
        }
    }

    public function setShaderValue(
        objectName:String,
        shaderName:String,
        parameterName:String,
        value:Float
    ):Void
    {
        for (entry in shaders)
        {
            if (
                entry.objectName != objectName ||
                entry.shaderName != shaderName ||
                entry.shader == null
            )
            {
                continue;
            }

            if (Std.isOfType(entry.shader, GlitchShader))
            {
                var glitch:GlitchShader = cast entry.shader;

                switch (parameterName)
                {
                    case "uSpeed":
                        glitch.setSpeed(value);

                    case "uFrequency":
                        glitch.setFrequency(value);

                    case "uWaveAmplitude":
                        glitch.setWaveAmplitude(value);

                    default:
                        trace(
                            "Saxe Stage: Unknown parameter: " +
                            parameterName
                        );
                }
            }
            else if (Std.isOfType(entry.shader, FlagEffect))
            {
                var flag:FlagEffect = cast entry.shader;

                switch (parameterName)
                {
                    case "uSpeed":
                        flag.setSpeed(value);

                    case "uFrequency":
                        flag.setFrequency(value);

                    case "uWaveAmplitude":
                        flag.setWaveAmplitude(value);

                    default:
                        trace(
                            "Saxe Stage: Unknown parameter: " +
                            parameterName
                        );
                }
            }
        }
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        for (entry in shaders)
        {
            if (entry.shader == null)
                continue;

            if (Std.isOfType(entry.shader, GlitchShader))
            {
                (cast entry.shader:GlitchShader).updateShader(elapsed);
            }
            else if (Std.isOfType(entry.shader, FlagEffect))
            {
                (cast entry.shader:FlagEffect).updateShader(elapsed);
            }
        }
    }

    function loadDefaultStage():Void
    {
        config = null;
        cameraZoom = 1.0;
        resetPositions();

        trace("Saxe Stage: Using default stage positions.");
    }

    public function clearStage():Void
    {
        for (sprite in sprites)
        {
            if (sprite == null)
                continue;

            sprite.shader = null;

            if (state != null)
                state.remove(sprite, true);

            sprite.destroy();
        }

        sprites = [];
        shaders = [];
    }

    override public function destroy():Void
    {
        clearStage();

        config = null;
        state = null;

        boyfriendPosition = null;
        opponentPosition = null;
        girlfriendPosition = null;

        super.destroy();
    }
}

class GlitchShader extends FlxShader
{
    @:glFragmentSource("
        #pragma header

        uniform float uTime;
        uniform float uSpeed;
        uniform float uFrequency;
        uniform float uWaveAmplitude;

        vec2 sineWave(vec2 pt)
        {
            float safeX = max(abs(pt.x), 0.001);
            float safeY = max(abs(pt.y), 0.001);

            float offsetX = sin(
                pt.y * uFrequency + uTime * uSpeed
            ) * (uWaveAmplitude / safeX * pt.y);

            float offsetY = sin(
                pt.x * uFrequency - uTime * uSpeed
            ) * (uWaveAmplitude / safeY * pt.x);

            pt.x += offsetX;
            pt.y += offsetY;

            return pt;
        }

        void main()
        {
            vec2 uv = sineWave(openfl_TextureCoordv);
            gl_FragColor = texture2D(bitmap, uv);
        }
    ")

    public function new()
    {
        super();

        uTime.value = [0.0];
        uSpeed.value = [0.3];
        uFrequency.value = [5.0];
        uWaveAmplitude.value = [0.1];
    }

    public function updateShader(elapsed:Float):Void
    {
        uTime.value[0] += elapsed;
    }

    public function setSpeed(value:Float):Void
    {
        uSpeed.value = [value];
    }

    public function setFrequency(value:Float):Void
    {
        uFrequency.value = [value];
    }

    public function setWaveAmplitude(value:Float):Void
    {
        uWaveAmplitude.value = [value];
    }
}

class FlagEffect extends FlxShader
{
    @:glFragmentSource("
        #pragma header

        uniform float uTime;
        uniform float uSpeed;
        uniform float uFrequency;
        uniform float uWaveAmplitude;

        vec2 sineWave(vec2 pt)
        {
            float y = sin(
                pt.y * uFrequency +
                10.0 * pt.x +
                uTime * uSpeed
            ) * uWaveAmplitude;

            float x = sin(
                pt.x * uFrequency +
                5.0 * pt.y +
                uTime * uSpeed
            ) * uWaveAmplitude;

            return vec2(pt.x + x, pt.y + y);
        }

        void main()
        {
            vec2 uv = sineWave(openfl_TextureCoordv);
            gl_FragColor = texture2D(bitmap, uv);
        }
    ")

    public function new()
    {
        super();

        uTime.value = [0.0];
        uSpeed.value = [2.0];
        uFrequency.value = [10.0];
        uWaveAmplitude.value = [0.02];
    }

    public function updateShader(elapsed:Float):Void
    {
        uTime.value[0] += elapsed;
    }

    public function setSpeed(value:Float):Void
    {
        uSpeed.value = [value];
    }

    public function setFrequency(value:Float):Void
    {
        uFrequency.value = [value];
    }

    public function setWaveAmplitude(value:Float):Void
    {
        uWaveAmplitude.value = [value];
    }
}
