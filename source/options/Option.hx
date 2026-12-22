
package options;

using StringTools;

import haxe.ds.StringMap;

class Option
{
    private static var values:StringMap<Dynamic> = new StringMap<Dynamic>();

    public var onChange:Void->Void = null;

    public var type:String = "bool";
    public var showBoyfriend:Bool = false;
    public var scrollSpeed:Float = 50;

    private var variable:String;

    public var defaultValue:Dynamic = null;
    public var curOption:Int = 0;
    public var options:Array<String> = null;

    public var changeValue:Dynamic = 1;
    public var minValue:Dynamic = null;
    public var maxValue:Dynamic = null;
    public var decimals:Int = 1;

    public var displayFormat:String = "%v";
    public var description:String = "";
    public var name:String = "Unknown";

    public function new(
        name:String,
        description:String = "",
        variable:String,
        type:String = "bool",
        defaultValue:Dynamic = null,
        ?options:Array<String> = null
    )
    {
        this.name = name;
        this.description = description;
        this.variable = variable;
        this.type = normalizeType(type);
        this.options = options != null ? options : [];

        if (defaultValue == null)
        {
            switch (this.type)
            {
                case "bool":
                    defaultValue = false;

                case "int" | "float":
                    defaultValue = 0;

                case "percent":
                    defaultValue = 1;

                case "string":
                    defaultValue = this.options.length > 0
                        ? this.options[0]
                        : "";
            }
        }

        this.defaultValue = defaultValue;

        if (!values.exists(variable))
            setValue(defaultValue);

        switch (this.type)
        {
            case "string":
                curOption = this.options.indexOf(getValue());

            case "percent":
                displayFormat = "%v%";
                changeValue = 0.01;
                minValue = 0;
                maxValue = 1;
                scrollSpeed = 0.5;
                decimals = 2;
        }
    }

    public function change():Void
    {
        if (onChange != null)
            onChange();
    }

    public function getValue():Dynamic
    {
        if (!values.exists(variable))
            return defaultValue;

        return values.get(variable);
    }

    public function setValue(value:Dynamic):Void
    {
        switch (type)
        {
            case "bool":
                value = value == true;

            case "int":
                value = Std.int(value);

            case "float" | "percent":
                value = Std.parseFloat(Std.string(value));

            case "string":
                value = Std.string(value);

                if (options.length > 0)
                {
                    var index = options.indexOf(value);

                    if (index < 0)
                    {
                        index = 0;
                        value = options[0];
                    }

                    curOption = index;
                }
        }

        values.set(variable, value);
    }

    public function setChild(child:Dynamic):Void
    {
    }

    public function get_text():String
    {
        return getDisplayValue();
    }

    public function set_text(newValue:String):String
    {
        return newValue;
    }

    public function getDisplayValue():String
    {
        var value = getValue();
        var result = displayFormat;

        result = result.replace("%v", Std.string(value));
        result = result.replace("%d", Std.string(defaultValue));

        return result;
    }

    public function changeValueBy(direction:Int):Void
    {
        switch (type)
        {
            case "bool":
                setValue(!getValue());

            case "string":
                if (options.length == 0)
                    return;

                curOption += direction;

                if (curOption < 0)
                    curOption = options.length - 1;

                if (curOption >= options.length)
                    curOption = 0;

                setValue(options[curOption]);

            case "int":
                var value:Float = getValue();
                value += changeValue * direction;

                if (minValue != null && value < minValue)
                    value = minValue;

                if (maxValue != null && value > maxValue)
                    value = maxValue;

                setValue(Std.int(value));

            case "float" | "percent":
                var value:Float = getValue();
                value += changeValue * direction;

                if (minValue != null && value < minValue)
                    value = minValue;

                if (maxValue != null && value > maxValue)
                    value = maxValue;

                var multiplier = Math.pow(10, decimals);
                value = Math.round(value * multiplier) / multiplier;

                setValue(value);
        }

        change();
    }

    private function normalizeType(value:String):String
    {
        return switch (value.toLowerCase().trim())
        {
            case "integer": "int";
            case "fl": "float";
            case "str": "string";
            case "bool" | "int" | "float" | "percent" | "string": value.toLowerCase().trim();
            default: "bool";
        };
    }

    public static function clearValues():Void
    {
        values = new StringMap<Dynamic>();
    }
}
