
package scripting;

enum SXCValue
{
    VNull;
    VNumber(value:Float);
    VString(value:String);
    VBool(value:Bool);

    VFunction(value:SXCFunction);
    VNative(value:SXCNativeFunction);
}
