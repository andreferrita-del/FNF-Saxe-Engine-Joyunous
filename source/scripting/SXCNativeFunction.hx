
package scripting;

class SXCNativeFunction
{
    public var name:String;
    public var minArgs:Int;
    public var maxArgs:Int;

    private var callback:Array<SXCValue>->SXCValue;

    public function new(
        name:String,
        minArgs:Int,
        maxArgs:Int,
        callback:Array<SXCValue>->SXCValue
    )
    {
        this.name = name;
        this.minArgs = minArgs;
        this.maxArgs = maxArgs;
        this.callback = callback;
    }

    public function call(args:Array<SXCValue>):SXCValue
    {
        if (args.length < minArgs)
            throw 'SXC: "$name" requires at least $minArgs arguments.';

        if (maxArgs >= 0 && args.length > maxArgs)
            throw 'SXC: "$name" accepts at most $maxArgs arguments.';

        return callback(args);
    }
}
