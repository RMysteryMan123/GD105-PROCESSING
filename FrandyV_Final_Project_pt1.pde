import processing.sound.*;
SoundFile song;

// Game state
boolean gameStarted = false;

// Falling note
float noteY = -50;
float noteX = 300;
float noteSpeed = 5;

// Target
float targetX = 300;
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
  // Highway line
  stroke(255);
  strokeWeight(6);
  line(width/2, 0, width/2, height);

  // Target
  fill(255);
  circle(targetX, targetY, 70);

  // Falling note
  fill(255);
  circle(noteX, noteY, 50);

  // Move the note
  if (gameStarted) {
    noteY += noteSpeed;
  }

  // Note missed by falling off screen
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

  // Effect countdown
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
  // Start game with spacebar
  if (!gameStarted && key == ' ') {
    gameStarted = true;
    song.play();
  }

  // Hit button
  if (key == 'a' || key == 'A') {
    float distance = dist(noteX, noteY, targetX, targetY);
    // Successful hit
    if (distance < 40) {
      hits++;
      showHit = true;
      showMiss = false;
      effectTimer = 30;
      noteY = -50;
    }

    // Wrong timing = miss
    else {
      misses++;
      showMiss = true;
      showHit = false;
      effectTimer = 30;
    }
  }
}
