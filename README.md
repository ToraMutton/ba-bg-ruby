# Blue Archive Background Generator (Ruby)

Generating Blue Archive's backgrounds purely in Ruby using basic geometry and pixel manipulation.
Rubyのみで数学的に描画する、ゲーム『ブルーアーカイブ』の背景ジェネレーターです。

## Sample Output / 出力サンプル
![Sample Output](./samples/output.png)

## Features / 特徴
- **Pure Ruby**: No external libraries (gems) required. Renders directly to PPM format.
  - 外部ライブラリ一切なし。標準機能のみでPPM画像を直接生成します。
- **Generative Art**: Every run generates a unique sky configuration (stars and clouds).
  - 星の軌跡と雲の配置は実行のたびにランダムに生成されます。
- **Hand-crafted Geometry**: Custom rendering engine for polygons, ellipses, and gradients.
  - 多角形、楕円、グラデーションなどを自前で計算して描画しています。

## Usage / 使い方
1. Run the script:
   `ruby ba_bg_gen.rb`
2. Convert the output PPM to PNG (requires ImageMagick):
   `magick t.ppm output.png`
