defmodule JSONRPC2.Spec.ResponseTest do
  alias JSONRPC2.Spec.Error
  alias JSONRPC2.Spec.Result
  alias JSONRPC2.Spec.Response

  use ExUnit.Case
  doctest Response

  describe "&parse/1" do
    test "one entity" do
      assert %Result{id: 1, result: "value"} = Response.parse(~s[{"jsonrpc":"2.0","id":1,"result":"value"}])
      assert(
        %Error{
          id: 1, error: %{code: 500, message: "msg", data: "data"}
        } =  Response.parse(~s[{"jsonrpc":"2.0","id":1,"error":{"code":500,"message":"msg","data":"data"}}])
      )

      assert(
        %Error{
          id: 1, error: %{code: -32600, message: "Invalid Response"}
        } =  Response.parse(~s[{"id":1,"result":"value"}])
      )

      assert(
        %Error{
          id: 1, error: %{code: -32600, message: "Invalid Response"}
        } =  Response.parse(~s[{"id":1,"error":{"code":1,"message":"msg"}}])
      )

      assert(
        %Error{
          id: nil, error: %{code: -32700, message: "Invalid JSON Response"}
        } = Response.parse(~s[{"jsonrpc":"2.0","id":1,"result":"value"])
      )
    end

    test "many entities" do
      res = Result.new(1, "value")
      error = Error.new(2, 500, "msg", "data")
      invalid_error =
        Error.new(
          2,
          -32600,
          "Invalid Response",
          %{
            "id" => 2,
            "error" => %{
              "code" => 500,
              "data" => "data",
              "message" => "msg"
            }
          }
        )

      assert(
        [^res, ^error] =
          Response.parse("""
          [
            {"jsonrpc":"2.0","id":1,"result":"value"},
            {"jsonrpc":"2.0","id":2,"error":{"code":500,"message":"msg","data":"data"}}
          ]
          """)
      )

      assert(
        [^res, ^invalid_error] =
          Response.parse("""
          [
            {"jsonrpc":"2.0","id":1,"result":"value"},
            {"id":2,"error":{"code":500,"message":"msg","data":"data"}}
          ]
          """)
      )

      assert(
        %Error{id: nil, error: %{code: -32700, message: "Invalid JSON Response"}} =
          Response.parse("""
          [
            {"jsonrpc":"2.0","id":1,"result":"value"},
            {"id":1,"error":{"code":500,"message":"msg","data":"data"}
          ]
          """)
      )
    end
  end
end
