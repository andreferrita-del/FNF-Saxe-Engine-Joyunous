
package scripting;

class SXCEnvironment
{
    private var values:Map<String, SXCValue>;
    private var constants:Map<String, Bool>;

    public var parent:SXCEnvironment;

    public function new(parent:SXCEnvironment = null)
    {
        this.parent = parent;

        values = new Map<String, SXCValue>();
        constants = new Map<String, Bool>();
    }

    public function define(
        name:String,
        value:SXCValue,
        isConstant:Bool = false
    ):Void
    {
        if (values.exists(name))
            throw 'Variable "$name" is already declared.';

        values.set(name, value);
        constants.set(name, isConstant);
    }

    public function get(name:String):SXCValue
    {
        if (values.exists(name))
            return values.get(name);

        if (parent != null)
            return parent.get(name);

        throw 'Undefined variable "$name".';
    }

    public function assign(
        name:String,
        value:SXCValue
    ):Void
    {
        if (values.exists(name))
        {
            if (constants.get(name))
                throw 'Cannot modify constant "$name".';

            values.set(name, value);
            return;
        }

        if (parent != null)
        {
            parent.assign(name, value);
            return;
        }

        throw 'Undefined variable "$name".';
    }

    public function exists(name:String):Bool
    {
        if (values.exists(name))
            return true;

        return parent != null && parent.exists(name);
    }

    public function isConstant(name:String):Bool
    {
        if (values.exists(name))
            return constants.get(name);

        if (parent != null)
            return parent.isConstant(name);

        return false;
    }

    public function createChild():SXCEnvironment
    {
        return new SXCEnvironment(this);
    }

    public function clear():Void
    {
        values = new Map<String, SXCValue>();
        constants = new Map<String, Bool>();
    }
}
