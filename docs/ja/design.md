# 設計と現時点の制限

[English](../design.md) · [Deutsch](../de/design.md) · [Français](../fr/design.md) · [Español](../es/design.md) · [简体中文](../zh-CN/design.md) · **日本語** · [한국어](../ko/design.md) · [Svenska](../sv/design.md) · [Suomi](../fi/design.md) · [Deutsch (Schweiz)](../de-CH/design.md) · [Afrikaans](../af/design.md)

AI Platform Control は、JCoNet LTD による DataCenter Tycoon の実験版 MOD です。AI Platform は Projects、Mining、Cloud に並ぶ第4のラックモードです。割り当てたラックの出力はすべてプラットフォームに送られ、会社には入りません。ほかのラックは従来どおり動きます。この版には割合による分配も、トークンの備蓄もありません。

稼働中で割り当て済みのラックだけが容量を決めます。現時点ではゲームが需要を容量以下に制限します。余分なラックは稼働し続け、未使用のトークンは保存も入金もされません。将来は需要が容量を超えた場合に不足量を表示し、ラック追加を促します。不要なラックは割り当てを維持したまま待機し、トークンを生成しない設計です。

[English · Design](../design.md)
