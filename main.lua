function love.load()
     local state = "title"
     local winner = nil

     wf = require("libraries/windfield")
     world = wf.newWorld(0, 0)
     ground = world:newRectangleCollider(100,400, 600, 100)
     ground:setType('static')

    win_height = 600
    win_width = 800

    player1= {}
    player1.collider= world: newRectangleCollider(400, 250, 10, 90)
    player1.collider: setFixedRotation(true)
    player1.x = 10
    player1.y = 300
    player1.width = 10
    player1.height = 90
    player1.speed = 300
    player1.score = 0

    player2= {}
    player2.x = win_width - 20
    player2.y = 300
    player2.width = 10
    player2.height = 90
    player2.speed = 300
    player2.score = 0

    ball = {}
    ball.x = 400
    ball.y = 400
    ball.width = 10
    ball.height = 10
    ball.dx = 10
    ball.dy = 10
    ball.speed = 25

    score_to_win = 5
end

function love.update(dt)
     local vy = 0

   if love.keyboard.isDown("up") then
        player2.y = player2.y - (player2.speed * dt)
   end

   if love.keyboard.isDown("down") then
        player2.y = player2.y + (player2.speed * dt)
   end

   if love.keyboard.isDown("w") then
        vy = vy * (player1.speed * dt)
   end

   if love.keyboard.isDown("s") then
        player1.y = player1.y + (player1.speed *dt)
   end

--[[    -- paddles wont go offscreen
   player1.y = math.max(0, math.min(win_height - player1.height, player1.y))
   player2.y = math.max(0, math.min(win_height - player2.height, player2.y)) ]]

   ball.x = ball.x + ball.dx * ball.speed * dt
   ball.y = ball.y + ball.dy * ball.speed * dt

   -- when ball hits the wall
   if ball.y < 0 then
        ball.y = 0
        ball.dy = -ball.dy --[[ flips in the vertical direction ]]
   elseif ball.y + ball.width + ball.height > win_height then 
        ball.y = win_height - (ball.width + ball.height)
        ball.dy = -ball.dy
   end

   if checkCollision(player1, ball) then
        ball.dx = -ball.dx
   end

   if checkCollision(player2, ball) then
        ball.dx = -ball.dx
   end

     world:update(dt)
     player1.y = player1.collider: getY()
     player1.x = player1.collider: getX()

   -- score 1 point 
   if ball.x + ball.width + ball.height< 0  then
          player2.score = player2.score + 1

   elseif ball.x + ball.width + ball.height > win_height then
          player1.score = player1.score + 1
   end
   

   -- win screen
   if player1.score >= score_to_win then
          winner = "player 1"
          state = "win"
   elseif player2.score >= score_to_win then
          winner = "player 2"
          state = "win"
   end
end

local gayvalue = true

if gayvalue == true then
     gayvalue = false 
end

function love.draw()
     

     -- net between the two paddles
     love.graphics.setColor(1,1,1)
     for y = 0, win_height, 40 do  -- for i = 0 to win_height step 40
          love.graphics.rectangle("fill", win_width/2, y, 4, 16)
     end

     -- player1
    love.graphics.setColor(1,0,1)
    love.graphics.rectangle("fill", player1.x, player1.y, player1.width, player1.height)

    -- player2 
    love.graphics.setColor(1,1,0)
    love.graphics.rectangle("fill", player2.x, player2.y, player2.width, player2.height)

    -- ball
    love.graphics.setColor(0,1,1)
    love.graphics.rectangle("fill", ball.x, ball.y, ball.width, ball.height)

    -- score
    love.graphics.setColor(1,1,1)
    love.graphics.printf(tostring(player1.score), 0, 20, win_width/2 - 30, "right")
    love.graphics.printf(tostring(player2.score), win_width/2+30, 20, win_width/2 +30, "left")

    world:draw()
end

function checkCollision(a, b)
    local a_left = a.x
    local a_right = a.x + a.width
    local a_top = a.y
    local a_bottom = a.y + a.height

    local b_left = b.x
    local b_right = b.x + b.width
    local b_bottom = b.y + b.height
    local b_top = b.y 

    return  a_right > b_left
        and a_left < b_right
        and a_bottom > b_top
        and a_top < b_bottom
end