defmodule Aperture.WebPushVectorTest do
  use ExUnit.Case, async: true

  # Published interoperability fixture, not deployment keys:
  # https://www.rfc-editor.org/rfc/rfc8291#section-5
  test "web_push matches the entire RFC 8291 section 5 record" do
    receiver =
      "BCVxsr7N_eNgVRqvHtD0zTZsEc6-VV-JvLexhqUzORcx" <>
        "aOzi6-AYWXvTBHm4bjyPjs7Vd8pZGH6SRpkNtoIAiw4"

    sender =
      "BP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27mlmlMoZIIg" <>
        "Dll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A8"

    pair = {decode(sender), decode("yfWPiYE-n46HLnH0KqZOF1fJJU3MYrct3AELtAQ-oRw")}

    record =
      WebPush.Encryption.encrypt_with(
        "When I grow up, I want to be a watermelon",
        receiver,
        "BTBZMqHH6r4Tts7J_aSIgg",
        pair,
        decode("DGv6ra1nlYgDCS1FRnbzlw")
      )

    assert record ==
             decode(
               "DGv6ra1nlYgDCS1FRnbzlwAAEABBBP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27ml" <>
                 "mlMoZIIgDll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A_yl95bQpu6cVPT" <>
                 "pK4Mqgkf1CXztLVBSt2Ks3oZwbuwXPXLWyouBWLVWGNWQexSgSxsj_Qulcy4a-fN"
             )
  end

  defp decode(text), do: Base.url_decode64!(text, padding: false)
end
