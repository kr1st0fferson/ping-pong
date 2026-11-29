function love.load()
     state = "title"
     winner = nil

    win_height = 600
    win_width = 800

    player1= {}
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

-- clamp
local function clamp(value, min, max)
     if value < min then
          return min
     elseif value > max then
          return max
     else
          return value
     end
end

local function serveBall()
     ball.x = win_height - (ball.width + ball.height) / 2
     ball.y = win_height - (ball.width + ball.height) /2
end

local function stopServe()
     ball.x = -10
     ball.y = 0
end

function love.update(dt)

   if love.keyboard.isDown("up") then
        player2.y = player2.y - (player2.speed * dt)
        player2.y = clamp(player2.y, 0, win_height)
   end

   if love.keyboard.isDown("down") then
        player2.y = player2.y + (player2.speed * dt)
        player2.y = clamp(player2.y, 0, win_height - player2.height)
   end

   if love.keyboard.isDown("w") then
        player1.y = player1.y - (player1.speed * dt)
        player1.y = clamp(player1.y, 0, win_height)
   end

   if love.keyboard.isDown("s") then
        player1.y = player1.y + (player1.speed * dt)
        player1.y = clamp(player1.y, 0, win_height - player1.height)

   end

   -- movement of the ball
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

   if checkCollision(player1, ball) then          -- if ball hits the paddle
        ball.dx = -ball.dx
   end

   if checkCollision(player2, ball) then          -- if ball hits the paddle 
        ball.dx = -ball.dx
   end

   -- score 1 point 
   if ball.x + ball.width + ball.height < 0  then
          player2.score = player2.score + 1
          serveBall()

   elseif ball.x + ball.width + ball.height > win_width then
          player1.score = player1.score + 1
          serveBall()
   end

   -- win screen
   if player1.score >= score_to_win then
     winner = "player 1"
     state = "win"
     stopServe()
   elseif player2.score >= score_to_win then
     winner = "player 2"
     state = "win"
     stopServe()
   end

end

function love.draw()
     local function write(text, y)
          love.graphics.printf(text, 0, y, win_height, "center")
     end

     if state == "title" then
          write("ping pong", win_height/2 - 30)
          write("w/s for player 1", win_height/2-10)
          write("up/down for player2", win_height/2+10)

     elseif state == "win" then
          write(winner .. " wins!", win_height/2-100)
          write("press space to play again", win_height/2-80)
          
     end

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

function love.keypressed(key)
     if key == "space" then
          if state == "title" then
               state = "play"
          elseif state == "win" then
               player1.score = 0
               player2.score = 0
               serveBall()
               state = "play"
          end
     end
end