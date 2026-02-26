Pixel = Struct.new(:r, :g, :b)
$img = Array.new(400) do
  Array.new(640) do Pixel.new(255,255,255) end
end

def pset(x, y, r=0, g=0, b=0, a=0.0)
  if x < 0 || x >= 640 || y < 0 || y >= 400 then return end
  $img[y][x].r = ($img[y][x].r * a + r * (1.0 - a)).to_i
  $img[y][x].g = ($img[y][x].g * a + g * (1.0 - a)).to_i
  $img[y][x].b = ($img[y][x].b * a + b * (1.0 - a)).to_i
end

def writeimage(name)
  open(name, "wb") do |f|
    f.puts("P6\n640 400\n255")
    $img.each do |a|
      a.each do |p| f.write(p.to_a.pack("ccc")) end
    end
  end
end

def fillcircle(x, y, rad, r=0, g=0, b=0, a=0.0)
  j0 = (y-rad).to_i; j1 = (y+rad).to_i
  i0 = (x-rad).to_i; i1 = (x+rad).to_i
  j0.step(j1) do |j|
    i0.step(i1) do |i|
      if (i-x)**2+(j-y)**2<rad**2
        if block_given? then yield(i,j) else pset(i,j,r,g,b,a) end
      end
    end
  end
end

def filldonut(x, y, r1, r2, r=0, g=0, b=0, a=0.0)
  j0 = (y-r1).to_i; j1 = (y+r1).to_i
  i0 = (x-r1).to_i; i1 = (x+r1).to_i
  j0.step(j1) do |j|
    i0.step(i1) do |i|
      d2 = (i-x)**2+(j-y)**2
      if r2**2 <= d2 && d2 <= r1**2
        if block_given? then yield(i,j) else pset(i,j,r,g,b,a) end
      end
    end
  end
end

def fillrect(x, y, w, h, r=0, g=0, b=0, a=0.0)
  j0 = (y-0.5*h).to_i; j1 = (y+0.5*h).to_i
  i0 = (x-0.5*w).to_i; i1 = (x+0.5*w).to_i
  j0.step(j1) do |j|
    i0.step(i1) do |i|
      if block_given? then yield(i,j) else pset(i,j,r,g,b,a) end
    end
  end
end

def fillellipse(x, y, rx, ry, r=0, g=0, b=0, a=0.0)
  j0 = (y-ry).to_i; j1 = (y+ry).to_i
  i0 = (x-rx).to_i; i1 = (x+rx).to_i
  j0.step(j1) do |j|
    i0.step(i1) do |i|
      if ((i-x).to_f/rx)**2 + ((j-y).to_f/ry)**2 < 1.0
        if block_given? then yield(i,j) else pset(i,j,r,g,b,a) end
      end
    end
  end
end

def fillrotellipse(x, y, rx, ry, theta, r=0, g=0, b=0, a=0.0)
  d = (if rx > ry then rx else ry end)
  j0 = (y-d).to_i; j1 = (y+d).to_i
  i0 = (x-d).to_i; i1 = (x+d).to_i
  j0.step(j1) do |j|
    i0.step(i1) do |i|
      dx = i - x; dy = j - y;
      px = dx*Math.cos(theta) - dy*Math.sin(theta)
      py = dx*Math.sin(theta) + dy*Math.cos(theta)
      if (px/rx)**2 + (py/ry)**2 < 1.0
        if block_given? then yield(i,j) else pset(i,j,r,g,b,a) end
      end
    end
  end
end

def filltriangle(x0, y0, x1, y1, x2, y2, r = 0, g = 0, b = 0, a = 0.0)
  if block_given?
    fillconvex([x0, x1, x2, x0], [y0, y1, y2, y0]) do |x,y| yield(x,y) end
    fillconvex([x0, x2, x1, x0], [y0, y2, y1, y0]) do |x,y| yield(x,y) end
  else
    fillconvex([x0, x1, x2, x0], [y0, y1, y2, y0], r, g, b, a)
    fillconvex([x0, x2, x1, x0], [y0, y2, y1, y0], r, g, b, a)
  end
end

def fillconvex(ax, ay, r=0, g=0, b=0, a=0.0)
  xmax = ax.max.to_i; xmin = ax.min.to_i
  ymax = ay.max.to_i; ymin = ay.min.to_i
  ymin.step(ymax) do |j|
    xmin.step(xmax) do |i|
     if isinside(i, j, ax, ay)
       if block_given? then yield(i,j) else pset(i,j,r,g,b,a) end
     end
    end
  end
end

def isinside(x, y, ax, ay)
  (ax.length-1).times do |i|
    if oprod(ax[i+1]-ax[i],ay[i+1]-ay[i],x-ax[i],y-ay[i])<0
      return false
    end
  end
  return true
end

def oprod(a, b, c, d)
  return a*d - b*c;
end

def fillline(x0, y0, x1, y1, w, r=0, g=0, b=0, a=0.0)
  dx = y1-y0; dy = x0-x1; n = 0.5*w / Math.sqrt(dx**2 + dy**2)
  dx = dx * n; dy = dy * n
  if block_given?
    fillconvex([x0-dx, x0+dx, x1+dx, x1-dx, x0-dx],
               [y0-dy, y0+dy, y1+dy, y1-dy, y0-dy]) do |x,y| yield(x,y) end
  else
    fillconvex([x0-dx, x0+dx, x1+dx, x1-dx, x0-dx],
               [y0-dy, y0+dy, y1+dy, y1-dy, y0-dy], r, g, b, a)
  end
end

def mypicture
  fillline(0, 0, 100, 100, 8, 0, 0, 0)
  writeimage("t.ppm")
  return
end

# ================================================================================
def clear
  height = $img.length
  width = $img[0].length
  height.times do |y|
    width.times do |x|
      $img[y][x].r = 255
      $img[y][x].g = 255
      $img[y][x].b = 255
    end
  end
end

def reset
  clear
  writeimage("t.ppm")
  return
end

def rdellipse
  100.times do
    x = rand(640); y = rand(310); r1 = rand(30)
    theta = rand(Math::PI)
    r = rand(255); g = rand(255)
    filldonut(x, y, r1, r1-2, r, g, 255, 0.3)
  end
  writeimage("t.ppm")
  return
end

def fillgrad(r1, g1, b1, r2, g2, b2, a = 0.0)
  hei = 400; wid = 640
  (hei).times do |y|
    t = y / (hei - 1.0) 
    r = (r1 * (1.0 - t) + r2 * t).to_i
    g = (g1 * (1.0 - t) + g2 * t).to_i
    b = (b1 * (1.0 - t) + b2 * t).to_i
    (wid).times do |x|
      pset(x, y, r, g, b, a)
    end
  end
end

def fillconvexvgrad(ax, ay, r1, g1, b1, r2, g2, b2, a=0.0)
  xmax = ax.max.to_i; xmin = ax.min.to_i
  ymax = ay.max.to_i; ymin = ay.min.to_i

  height = (ymax - ymin).to_f
  height = 1.0 if height <= 0

  ymin.step(ymax) do |y|
    
    t = (y - ymin) / height
    r = (r1 * (1.0 - t) + r2 * t).to_i
    g = (g1 * (1.0 - t) + g2 * t).to_i
    b = (b1 * (1.0 - t) + b2 * t).to_i

    xmin.step(xmax) do |x|
     if isinside(x, y, ax, ay)
       pset(x, y, r, g, b, a)
     end
    end
  end
end

def filllinevgrad(x0, y0, x1, y1, w, r1, g1, b1, r2, g2, b2, a=0.0)
  dx = y1-y0; dy = x0-x1; n = 0.5*w / Math.sqrt(dx**2 + dy**2)
  dx = dx * n; dy = dy * n
  ax = [x0-dx, x0+dx, x1+dx, x1-dx, x0-dx]
  ay = [y0-dy, y0+dy, y1+dy, y1-dy, y0-dy]
  fillconvexvgrad(ax, ay, r1, g1, b1, r2, g2, b2, a)
end

def arc(cx, cy, deg1, deg2, r1, r2 = r1 - 1,r=0, g=0, b=0, a=0.0)
  theta1 = deg1 * Math::PI / 180.0
  theta2 = deg2 * Math::PI / 180.0
  j0 = (cy - r1).to_i; j1 = (cy + r1).to_i
  i0 = (cx - r1).to_i; i1 = (cx + r1).to_i
  j0.step(j1) do |j|
    i0.step(i1) do |i|
      d2 = (i - cx)**2 + (j - cy)**2
      if r2**2 <= d2 && d2 <= r1**2
        angle = Math.atan2(j - cy, i - cx)
        if angle >= theta1 && angle <= theta2
          pset(i, j, r, g, b, a)
        end
      end
    end
  end
end

def cloud(cx, cy, cr, num, r, g, b, a)
  num.times do
    xset = rand(cr * 2.0) - cr
    yset = rand(cr * 2.0) - cr
    
    x = cx + xset
    y = cy + yset
    
    rx = rand(30) + 20
    ry = rand(30) + 15

    fillellipse(x.to_i, y.to_i, rx, ry, r, g, b, a)
  end
end

def bluearchive
  fillgrad(12, 25, 51, 80, 121, 174) # 最背面の空

  # 円弧
  skyx = 80; skyy = -100

  100.times do
    # 色
    str = rand(50) + 180
    stg = rand(50) + 200
    stb = 255
      
    # 太さ
    r1 = rand(400) + 50
    r2= r1 - 1

    deg1 = rand(180)

    # 弧の長さ
    arclength = rand(60.0) + 5.0
    deg2 = deg1 + arclength

    arc(skyx, skyy, deg1, deg2, r1, r2, str, stg, stb, 0.45)
  end 

  # 星
  100.times do 
    starx = rand(640) 
    stary = rand(200)
    stara = rand()
    pset(starx, stary, 255, 255, 255, stara)
  end

  # 雲
    # 青雲
    cloud(100, 290, 150, 400, 95, 123, 167, 0.9)
    cloud(320, 300, 200, 400, 95, 123, 167, 0.9)
    cloud(540, 310, 250, 400, 95, 123, 167, 0.9)

    # 白雲
    cloud(0, 400, 200, 600, 242, 246, 247, 0.95)
    cloud(150, 400, 150, 600, 242, 246, 247, 0.95)
    cloud(200, 400, 150, 600, 242, 246, 247, 0.95)
    cloud(320, 400, 230, 600, 242, 246, 247, 0.95)
    cloud(400, 400, 280, 600, 242, 246, 247, 0.95)
    cloud(480, 400, 300, 400, 242, 246, 247, 0.95)
    cloud(640, 400, 200, 300, 242, 246, 247, 0.95)
    cloud(620, 300, 15, 50, 242, 246, 247, 0.95)

  # 窓枠
  frr = 4
  frg = 5
  frb = 6
  
    # 横線
      # 下端の線
      ybase = 302 
      fillline(0, ybase, 640, ybase, 3.5, 111, 121, 131)
      
      # 中間線
      fillline(0, ybase - 62, 640, ybase - 62, 1.9, frr, frg, frb)
      fillline(0, ybase - 54, 640, ybase - 54, 1.9, frr, frg, frb)
      fillline(0, ybase - 46, 640, ybase - 46, 1.9, frr, frg, frb)
      fillline(0, ybase - 38, 640, ybase - 38, 1.9, frr, frg, frb)

    # 縦線
      # 太線
        spaceup = 24  # 線の間隔(上)
        spacedw = 26  # 線の間隔(下)
        13.times do |i|
          winbup = 176 + spaceup * i
          winbdw = 164 + spacedw * i
          fillline(winbup, 0, winbdw, ybase, 2, frr, frg, frb)
        end

        fillline(22, 0, 3, ybase, 2, frr, frg, frb)
        fillline(46, 0, 29, ybase, 2, frr, frg, frb)

        fillline(594, 0, 611, ybase, 2, frr, frg, frb)
        fillline(618, 0, 637, ybase, 2, frr, frg, frb)

      # 細線
        14.times do |i|
          wintup = 164 + spaceup * i
          wintdw = 151 + spacedw * i
          fillline(wintup, 0, wintdw, ybase, 1, frr, frg, frb)
        end

        fillline(58, 0, 42, ybase, 1, frr, frg, frb)
        fillline(34, 0, 16, ybase, 1, frr, frg, frb)
        fillline(10, 0, -10, ybase, 1, frr, frg, frb)

        fillline(582, 0, 598, ybase, 1, frr, frg, frb)
        fillline(606, 0, 624, ybase, 1, frr, frg, frb)
        fillline(630, 0, 650, ybase, 1, frr, frg, frb)

  
  # 左の柱
    axl = [70, 150, 135, 55, 70]
    ayl = [0, 0, 304, 304, 0]
    
    r1 = 57; g1 = 65; b1 = 104 # 上側の色
    r2 = 70; g2 = 135; b2 = 201 # 下側の色

    fillconvexvgrad(axl, ayl, r1, g1, b1, r2, g2, b2, 0.0)

    fillline(56, 301, 136, 301, 1, frr, frg, frb) # 下線
    filllinevgrad(76, 0, 61, 304, 3, 32, 40, 79, 39, 81, 137, 0.1) # 青線
    filllinevgrad(142, 0, 127, 304, 1, 133, 156, 192, 229, 249, 255, 0.3) # 白線内側
    filllinevgrad(150, 0, 135, 304, 1, 133, 156, 192, 229, 249, 255, 0.1) # 白線外側

  
  # 右の柱
    x0r = 490; y0r = 0   # 左上
    x1r = 570; y1r = 0   # 右上
    x2r = 585; y2r = 304  # 右下
    x3r = 505; y3r = 304  # 左下

    axr = [490, 570, 585, 505, 490]
    ayr = [0, 0, 304, 304, 0]

    fillconvexvgrad(axr, ayr, r1, g1, b1, r2, g2, b2, 0.0)

    fillline(504, 301, 584, 301, 1, frr, frg, frb) # 下線
    filllinevgrad(564, 0, 579, 304, 3, 32, 40, 79, 39, 81, 137, 0.1) # 青線
    filllinevgrad(498, 0, 513, 304, 1, 133, 156, 192, 229, 249, 255, 0.3) # 白線内側
    filllinevgrad(490, 0, 505, 304, 1, 133, 156, 192, 229, 249, 255, 0.1) # 白線外側

  # 床
    floorr = 160; floorg = 211; floorb = 240
    fillrect(320, 352, 640, 96, floorr, floorg, floorb)

    #光の反射
      lgtr = 249
      lgtg = 249
      lgtb = 249
    
      # グラデーション
      axlight = [0, 640, 640, 0, 0]
      aylight = [304, 304, 375, 375, 304]

      # 光の青 r1, g1, b1　→ 床の色 r2, g2, b2
      fillconvexvgrad(axlight, aylight, lgtr, lgtg, lgtb, floorr, floorg, floorb, 0.2)

    # 影
      # 柱
      20.times do |i|
        # 左
        sdlx = 43 + i
        bigsdlx = [sdlx, sdlx + 80, sdlx - 180, sdlx - 260, sdlx]
        bigsdly = [304, 304, 380, 380, 304]

        fillconvex(bigsdlx, bigsdly, 81, 151, 211, 0.95)

        # 右
        sdrx = 493 + i 
        bigsdrx = [sdrx, sdrx + 80, sdrx + 340, sdrx + 260, sdrx]
        bigsdry = [304, 304, 380, 380, 304]

        fillconvex(bigsdrx, bigsdry, 81, 151, 211, 0.95)
      end

      # 窓枠
      13.times do |i|
        slineup = 164 + 26 * i; slinedw = 2 + 53 * i
        sthick = 4 - ((slineup - 320).abs / 56.0)
          fillline(slineup, 304, slinedw, 380, sthick, floorr, floorg, floorb, 0.3)
      end

      # 机
        desksdx = [287, 351, 353, 285, 287]
        desksdy = [308, 308, 311, 311, 308]

        fillconvex(desksdx, desksdy, 94, 137, 181, 0.3)

    # 机と椅子
      # 椅子
      chairx = [313, 324, 324, 313, 313]
      chairy = [280, 280, 288, 288, 280]

      fillconvex(chairx, chairy, 108, 145, 183,)
      # 机
      deskx = [287, 351, 351, 287, 287]
      desky = [288, 288, 308, 308, 288]

      fillconvexvgrad(deskx, desky, 46, 78, 111, 43, 92, 143)
        #模様
        filldonut(319, 295, 5, 4, 129, 156, 184, 0.6)
        fillline(319, 293, 319, 299, 2, 129, 156, 184, 0.4)
        fillline(314, 304, 324, 304, 1, 129, 156, 184, 0.6)
        fillline(314, 302, 319, 302, 1, 129, 156, 184, 0.6)
        fillline(319, 306, 324, 306, 1, 129, 156, 184, 0.6)


  writeimage("t.ppm")
  return 
end

bluearchive
