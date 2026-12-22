
package scripting;

import scripting.SXCToken.SXCTokenType;

class SXCInterpreter
{
    public var environment:SXCEnvironment;

    public function new()
    {
        environment = new SXCEnvironment();
        registerBuiltins();
    }

    public function callGlobal(
        name:String,
        args:Array<SXCValue> = null
    ):SXCValue
    {
        if (args == null)
            args = [];

        var value = environment.get(name);

        return switch (value)
        {
            case VFunction(fn):
                callFunction(fn, args);

            case VNative(native):
                native.call(args);

            default:
                throw 'SXC: "$name" is not callable.';
        };
    }

    // --------------------------------------------------
    // BUILT-IN FUNCTIONS
    // --------------------------------------------------

    private function registerBuiltins():Void
    {
        defineNative("print", 0, -1, function(args)
        {
            var output:Array<String> = [];

            for (value in args)
                output.push(stringify(value));

            trace(output.join(" "));
            return SXCValue.VNull;
        });

        defineNative("trace", 0, -1, function(args)
        {
            var output:Array<String> = [];

            for (value in args)
                output.push(stringify(value));

            trace(output.join(" "));
            return SXCValue.VNull;
        });

        defineNative("typeOf", 1, 1, function(args)
        {
            return SXCValue.VString(getType(args[0]));
        });

        defineNative("toString", 1, 1, function(args)
        {
            return SXCValue.VString(stringify(args[0]));
        });

        defineNative("toNumber", 1, 1, function(args)
        {
            return SXCValue.VNumber(toNumber(args[0]));
        });

        defineNative("toBool", 1, 1, function(args)
        {
            return SXCValue.VBool(isTruthy(args[0]));
        });

        defineNative("length", 1, 1, function(args)
        {
            return switch (args[0])
            {
                case VString(value):
                    SXCValue.VNumber(value.length);

                default:
                    throw "SXC: length() requires a string.";
            };
        });

        defineNative("sqrt", 1, 1, function(args)
        {
            return SXCValue.VNumber(
                Math.sqrt(requireNumber(args[0]))
            );
        });

        defineNative("abs", 1, 1, function(args)
        {
            return SXCValue.VNumber(
                Math.abs(requireNumber(args[0]))
            );
        });

        defineNative("floor", 1, 1, function(args)
        {
            return SXCValue.VNumber(
                Math.floor(requireNumber(args[0]))
            );
        });

        defineNative("ceil", 1, 1, function(args)
        {
            return SXCValue.VNumber(
                Math.ceil(requireNumber(args[0]))
            );
        });

        defineNative("round", 1, 1, function(args)
        {
            return SXCValue.VNumber(
                Math.round(requireNumber(args[0]))
            );
        });

        defineNative("min", 2, 2, function(args)
        {
            return SXCValue.VNumber(
                Math.min(
                    requireNumber(args[0]),
                    requireNumber(args[1])
                )
            );
        });

        defineNative("max", 2, 2, function(args)
        {
            return SXCValue.VNumber(
                Math.max(
                    requireNumber(args[0]),
                    requireNumber(args[1])
                )
            );
        });

        defineNative("random", 0, 2, function(args)
        {
            if (args.length == 0)
                return SXCValue.VNumber(Math.random());

            if (args.length == 1)
            {
                var max = requireNumber(args[0]);

                return SXCValue.VNumber(
                    Math.random() * max
                );
            }

            var min = requireNumber(args[0]);
            var max = requireNumber(args[1]);

            if (min > max)
                throw "SXC: random() minimum exceeds maximum.";

            return SXCValue.VNumber(
                min + Math.random() * (max - min)
            );
        });

        defineNative("exists", 1, 1, function(args)
        {
            var name = requireString(args[0]);

            return SXCValue.VBool(
                environment.exists(name)
            );
        });

        defineNative("assert", 1, 2, function(args)
        {
            if (!isTruthy(args[0]))
            {
                var message = args.length == 2
                    ? stringify(args[1])
                    : "Assertion failed.";

                throw "SXC: " + message;
            }

            return SXCValue.VNull;
        });
    }

    private function defineNative(
        name:String,
        minArgs:Int,
        maxArgs:Int,
        callback:Array<SXCValue>->SXCValue
    ):Void
    {
        environment.define(
            name,
            SXCValue.VNative(
                new SXCNativeFunction(
                    name,
                    minArgs,
                    maxArgs,
                    callback
                )
            )
        );
    }

    // --------------------------------------------------
    // EXECUTION
    // --------------------------------------------------

    public function interpret(
        statements:Array<SXCStatement>
    ):Void
    {
        for (statement in statements)
            execute(statement);
    }

    private function execute(statement:SXCStatement):Void
    {
        switch (statement)
        {
            case Expression(expression):
                evaluate(expression);

            case Var(name, initializer):
                var value = initializer == null
                    ? SXCValue.VNull
                    : evaluate(initializer);

                environment.define(name, value);

            case Const(name, initializer):
                environment.define(
                    name,
                    evaluate(initializer),
                    true
                );

            case Block(statements):
                executeBlock(
                    statements,
                    environment.createChild()
                );

            case If(condition, thenBranch, elseBranch):
                if (isTruthy(evaluate(condition)))
                    execute(thenBranch);
                else if (elseBranch != null)
                    execute(elseBranch);

            case While(condition, body):
                var iterations = 0;

                while (isTruthy(evaluate(condition)))
                {
                    execute(body);

                    iterations++;

                    if (iterations > 100000)
                        throw "SXC: Loop iteration limit exceeded.";
                }

            case Function(name, parameters, body):
                var functionValue = new SXCFunction(
                    name,
                    parameters,
                    body,
                    environment
                );

                environment.define(
                    name,
                    SXCValue.VFunction(functionValue)
                );

            case Return(value):
                throw new SXCReturn(evaluate(value));
        }
    }

    private function executeBlock(
        statements:Array<SXCStatement>,
        blockEnvironment:SXCEnvironment
    ):Void
    {
        var previous = environment;
        environment = blockEnvironment;

        try
        {
            for (statement in statements)
                execute(statement);
        }
        catch (error:Dynamic)
        {
            environment = previous;
            throw error;
        }

        environment = previous;
    }

    // --------------------------------------------------
    // FUNCTIONS
    // --------------------------------------------------

    private function callFunction(
        fn:SXCFunction,
        arguments:Array<SXCValue>
    ):SXCValue
    {
        if (arguments.length != fn.arity())
        {
            throw 'SXC: Function "${fn.name}" expects ' +
                fn.arity() + ' arguments.';
        }

        var functionEnvironment =
            fn.closure.createChild();

        for (i in 0...fn.parameters.length)
        {
            functionEnvironment.define(
                fn.parameters[i],
                arguments[i]
            );
        }

        try
        {
            executeBlock(
                fn.body,
                functionEnvironment
            );
        }
        catch (error:SXCReturn)
        {
            return error.value;
        }

        return SXCValue.VNull;
    }

    // --------------------------------------------------
    // EXPRESSIONS
    // --------------------------------------------------

    private function evaluate(
        expression:SXCExpression
    ):SXCValue
    {
        return switch (expression)
        {
            case Literal(value):
                value;

            case Variable(name):
                environment.get(name);

            case Assign(name, value):
                var result = evaluate(value);
                environment.assign(name, result);
                result;

            case Grouping(expression):
                evaluate(expression);

            case Unary(op, right):
                evaluateUnary(
                    op.type,
                    evaluate(right)
                );

            case Binary(left, op, right):
                evaluateBinary(
                    evaluate(left),
                    op.type,
                    evaluate(right)
                );

            case Logical(left, op, right):
                var leftValue = evaluate(left);

                if (op.type == SXCTokenType.OR)
                {
                    if (isTruthy(leftValue))
                        leftValue;
                    else
                        evaluate(right);
                }
                else
                {
                    if (!isTruthy(leftValue))
                        leftValue;
                    else
                        evaluate(right);
                }

            case Call(callee, arguments):
                var functionValue = evaluate(callee);
                var values:Array<SXCValue> = [];

                for (argument in arguments)
                    values.push(evaluate(argument));

                switch (functionValue)
                {
                    case VFunction(fn):
                        callFunction(fn, values);

                    case VNative(native):
                        native.call(values);

                    default:
                        throw "SXC: Only functions can be called.";
                }

            case Get(object, name):
                throw "SXC: Object properties are not implemented.";

            case Set(object, name, value):
                throw "SXC: Object properties are not implemented.";
        };
    }

    // --------------------------------------------------
    // OPERATORS
    // --------------------------------------------------

    private function evaluateUnary(
        opType:SXCTokenType,
        right:SXCValue
    ):SXCValue
    {
        return switch (opType)
        {
            case MINUS:
                SXCValue.VNumber(
                    -requireNumber(right)
                );

            case NOT:
                SXCValue.VBool(!isTruthy(right));

            default:
                throw "SXC: Unknown unary operator.";
        };
    }

    private function evaluateBinary(
        leftValue:SXCValue,
        opType:SXCTokenType,
        rightValue:SXCValue
    ):SXCValue
    {
        return switch (opType)
        {
            case PLUS:
                switch ([leftValue, rightValue])
                {
                    case [VNumber(a), VNumber(b)]:
                        VNumber(a + b);

                    case [VString(a), VString(b)]:
                        VString(a + b);

                    case [VString(a), VNumber(b)]:
                        VString(a + Std.string(b));

                    case [VNumber(a), VString(b)]:
                        VString(Std.string(a) + b);

                    default:
                        throw "SXC: Invalid operands for '+'.";
                };

            case MINUS, MULTIPLY, DIVIDE, MODULO,
                 GREATER, GREATER_EQUAL, LESS, LESS_EQUAL:

                var a = requireNumber(leftValue);
                var b = requireNumber(rightValue);

                switch (opType)
                {
                    case MINUS: VNumber(a - b);
                    case MULTIPLY: VNumber(a * b);

                    case DIVIDE:
                        if (b == 0)
                            throw "SXC: Division by zero.";

                        VNumber(a / b);

                    case MODULO:
                        if (b == 0)
                            throw "SXC: Modulo by zero.";

                        VNumber(a % b);

                    case GREATER: VBool(a > b);
                    case GREATER_EQUAL: VBool(a >= b);
                    case LESS: VBool(a < b);
                    case LESS_EQUAL: VBool(a <= b);

                    default: VNull;
                };

            case EQUAL:
                VBool(valuesEqual(leftValue, rightValue));

            case NOT_EQUAL:
                VBool(!valuesEqual(leftValue, rightValue));

            default:
                throw "SXC: Unknown binary operator.";
        };
    }

    // --------------------------------------------------
    // VALUE HELPERS
    // --------------------------------------------------

    private function requireNumber(value:SXCValue):Float
    {
        return switch (value)
        {
            case VNumber(number):
                number;

            default:
                throw "SXC: Expected a number.";
        };
    }

    private function requireString(value:SXCValue):String
    {
        return switch (value)
        {
            case VString(string):
                string;

            default:
                throw "SXC: Expected a string.";
        };
    }

    private function toNumber(value:SXCValue):Float
    {
        return switch (value)
        {
            case VNumber(number):
                number;

            case VBool(boolean):
                boolean ? 1 : 0;

            case VString(string):
                var number = Std.parseFloat(string);

                if (Math.isNaN(number))
                    throw "SXC: Cannot convert string to number.";

                number;

            default:
                throw "SXC: Cannot convert value to number.";
        };
    }

    private function isTruthy(value:SXCValue):Bool
    {
        return switch (value)
        {
            case VNull: false;
            case VBool(value): value;
            default: true;
        };
    }

    private function stringify(value:SXCValue):String
    {
        return switch (value)
        {
            case VNull:
                "null";

            case VNumber(number):
                Std.string(number);

            case VString(string):
                string;

            case VBool(boolean):
                boolean ? "true" : "false";

            case VFunction(fn):
                '<function ${fn.name}>';

            case VNative(native):
                '<native ${native.name}>';
        };
    }

    private function getType(value:SXCValue):String
    {
        return switch (value)
        {
            case VNull: "null";
            case VNumber(_): "number";
            case VString(_): "string";
            case VBool(_): "boolean";
            case VFunction(_): "function";
            case VNative(_): "native";
        };
    }

    private function valuesEqual(
        a:SXCValue,
        b:SXCValue
    ):Bool
    {
        return switch ([a, b])
        {
            case [VNull, VNull]: true;
            case [VBool(x), VBool(y)]: x == y;
            case [VNumber(x), VNumber(y)]: x == y;
            case [VString(x), VString(y)]: x == y;
            default: false;
        };
    }
}
