
package scripting;

class SXCFunction
{
    public var name:String;
    public var parameters:Array<String>;
    public var body:Array<SXCStatement>;
    public var closure:SXCEnvironment;

    public function new(
        name:String,
        parameters:Array<String>,
        body:Array<SXCStatement>,
        closure:SXCEnvironment
    )
    {
        this.name = name;
        this.parameters = parameters;
        this.body = body;
        this.closure = closure;
    }

    public function arity():Int
    {
        return parameters.length;
    }
}
