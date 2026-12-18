import processing.sound.*;
SoundFile song;

// Game state
boolean gameStarted = false;

// Falling note
float noteY = -50;
float noteX = 300;
float noteSpeed = 5;

// Target
float targetY = 500;

// Score
int misses = 0;
int hits = 0;

// Effects
boolean showHit = false;
boolean showMiss = false;
int effectTimer = 0;

void setup() {
  size(600, 600);
  song = new SoundFile(this, "takewhatyouwant.mp3");
  textSize(24);
  textAlign(CENTER, CENTER);
}

void draw() {
  background(#151313);
  // 5 lanes
  stroke(255);
  strokeWeight(6);
  line(100, 0, 100, height);
  line(200, 0, 200, height);
  line(300, 0, 300, height);
  line(400, 0, 400, height);
  line(500, 0, 500, height);

  // Target circles
  fill(255);
  circle(100, targetY, 70);
  circle(200, targetY, 70);
  circle(300, targetY, 70);
  circle(400, targetY, 70);
  circle(500, targetY, 70);

  // Key labels
  fill(0);
  textAlign(CENTER, CENTER);
  text("D", 100, targetY);
  text("F", 200, targetY);
  text("J", 300, targetY);
  text("K", 400, targetY);
  text("L", 500, targetY);

  // Falling note
  fill(255);
  circle(noteX, noteY, 50);

  // Move note
  if (gameStarted) {
    noteY += noteSpeed;
  }

  // Missed note
  if (noteY > height) {
    misses++;
    showMiss = true;
    showHit = false;
    effectTimer = 30;
    noteY = -50;
  }

  // Hit effect
  if (showHit) {
    fill(0, 255, 0);
    circle(100, 100, 100);
  }

  // Miss effect
  if (showMiss) {
    fill(255, 0, 0);
    circle(100, 100, 100);
  }

  // Effect timer
  if (effectTimer > 0) {
    effectTimer--;
  } else {
    showHit = false;
    showMiss = false;
  }

  // UI
  fill(255);
  textAlign(LEFT, TOP);
  text("Hits: " + hits, 20, 20);
  textAlign(RIGHT, TOP);
  text("Misses: " + misses, width - 20, 20);
}

void keyPressed() {
  // Start game
  if (!gameStarted && key == ' ') {
    gameStarted = true;
    song.play();
  }

  if (key == 'd' || key == 'D' ||
    key == 'f' || key == 'F' ||
    key == 'j' || key == 'J' ||
    key == 'k' || key == 'K' ||
    key == 'l' || key == 'L') {
    float distance = dist(noteX, noteY, 300, targetY);
    // Successful hit
    if (distance < 40) {
      hits++;
      showHit = true;
      showMiss = false;
      effectTimer = 30;
      noteY = -50;
    }

    // Wrong timing
    else {
      misses++;
      showMiss = true;
      showHit = false;
      effectTimer = 30;
    }
  }
}

//hitting note needs to work when hitting a bit early when touching the circle
//if i press k it should not count when the note is on j circle
