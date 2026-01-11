import java.util.ArrayList;

PImage img, m;
float threshold = 50;      // starting brightness threshold
float maxThreshold = 180; 
float step = 1.5; 
float brightenStep = 1.03; 
float grayFactor = 0;      // interpolation factor for gradual graying
float grayStep = 1.9;      // speed of grayscale transition
boolean fill = true;
boolean avgLine = true;
float lineLength = 200;

//More Parameter
float density = 20;
float particleDistribution = 50;
float rate = 30;


void setup() {
  img = loadImage("forest.jpg");
  windowResize(img.width, img.height);
  frameRate(rate);
}

void draw() {
  
  img.loadPixels();
  PImage temp = img.copy();
  
  if(threshold < maxThreshold) {
  for (int i = 0; i < temp.pixels.length; i++) {
    color c = temp.pixels[i];
    float b = brightness(temp.pixels[i]);
    if (b < threshold) {
      // graying out the pixels below threshold
      float gray = 0.3*red(c) + 0.59*green(c) + 0.114*blue(c);
      float r = lerp(red(c), gray, grayFactor);
      float g = lerp(green(c), gray, grayFactor);
      float bl = lerp(blue(c), gray, grayFactor);
      temp.pixels[i] = color(r, g, bl);
      
    } else if (b > maxThreshold){
      // enhance bright pixels above threshold
      float r = red(temp.pixels[i]) * brightenStep;
      float g = green(temp.pixels[i]) * brightenStep;
      float bl = blue(temp.pixels[i]) * brightenStep;
      temp.pixels[i] = color(constrain(r, 0, 255), constrain(g, 0, 255), constrain(bl, 0, 255));
    }
  }
  //Replacing the old pixels with the new one
  temp.updatePixels();
  image(temp, 0, 0);
  
  //If the maxThreshold is reached, stop the graying process
  threshold += step;
  grayFactor += grayStep;
  grayFactor = constrain(grayFactor, 0, 1);  // ensure it doesn't exceed 1
  }
  
  //print(threshold); //for debugging
  
  //Next step: drawing the light with imageFill(), avgLine(), and fractal()
  if(int(threshold) == maxThreshold){
    
    if(fill){
      imageFill(temp);
      filter(POSTERIZE,50);
      fill = false;
    }
    delay(5);
    if(avgLine){
      averageLine(temp);
    }
    delay(5);
    fractal(temp);
  }
}

void imageFill(PImage img){ // fill the image with random rgb color below a threshold brightness
  img.loadPixels();

  for (int y = 0; y < img.height; y++) {
    color randomColor; // choose a random color
    while (true) {
      float r = random(0, 255);
      float g = random(0, 255);
      float b = random(0, 255);
      float bness = 0.3*r + 0.59*g + 0.11*b;
      if (bness <= maxThreshold) {
          randomColor = color(r, g, b);
        break;
      }
  }
    for (int x = 0; x < img.width; x++) {
      int curr = y * img.width + x;
      color c = img.pixels[curr];

      if (brightness(c) < maxThreshold) {
        // fill the gray area with random color
        img.pixels[curr] = randomColor;
      }
    }
  }

  img.updatePixels();
  image(img, 0, 0);
  
}

void averageLine(PImage img) { // gradually average out the line color
  img.loadPixels();
  for (int y = 0; y < img.height; y++) {
    float sumR = 0, sumG = 0, sumB = 0;
    boolean uniform = true;
    color firstC = img.pixels[y * img.width]; // first pixel of the row
    
    // compute sum of colors and check uniformity
    for (int x = 0; x < img.width; x++) {
      int idx = y * img.width + x;
      color c = img.pixels[idx];
      sumR += red(c);
      sumG += green(c);
      sumB += blue(c);
      
      if (c != firstC) uniform = false;
    }
    
    // average color for the row
    color avgColor = color(sumR / img.width, sumG / img.width, sumB / img.width);
    
    // assign pixels
    for (int x = 0; x < img.width; x++) {
      int idx = y * img.width + x;
      if(brightness(img.pixels[idx]) < maxThreshold){
        if (uniform && y > 0) {
          // copy previous line if the line is just a same color
          img.pixels[idx] = img.pixels[idx - img.width];
        } else {
          // use average color
          img.pixels[idx] = avgColor;
        }
      }
    }
  }
  img.updatePixels();
  image(img, 0, 0);
}

void fractal(PImage img){ // iterate over the image pixels and place random bright pixel
  img.loadPixels();
  for (int y = 0; y < img.height; y++) {
    color[] row = new color[img.width];
    color[] newRow = new color[img.width];
    for (int x = 0; x < img.width; x++) {
      int idx = y * img.width + x;
      row[x] = img.pixels[idx];
    }
    newRow = sortRow(row, y); // name sort but actually random pixel placing
    for (int x = 0; x < img.width; x++) {
      //int idx = y * img.width + x;
      fill(newRow[x]); // fill the area
      noStroke();
      circle(x,y,1);
    }
  }
  //img.updatePixels(); //for debugging
  //image(img, 0, 0); //for debugging
}

color[] sortRow(color[] row, float y){ 
  // make an array storing smaller array[pixel location, pixel color]
  // distribute the pixel from the bright area randomly over the row
  // particleDistribution set to 1 in 50 or 10 chance
  color[] newRow = new color[row.length];
  arrayCopy(row, newRow);
  ArrayList<int[]> tempRow = new ArrayList<int[]>();
  
  for(int i = 0; i < img.width; i++){
    int[] data = {i, row[i]};
    if(brightness(row[i])>maxThreshold){tempRow.add(data);}
  }
  
  if(tempRow.size() == 0){return row;}
  
  for(int i = 0; i < img.width; i++){
    if(brightness(row[i])<maxThreshold){
      int flag = (int) random(0, particleDistribution); // 1 in 50
      int rand = (int) random(0, tempRow.size()-1);
      
      if(flag == 0){
        color getColor = (color) tempRow.get(rand)[1];
        newRow[i] = getColor;
        pushMatrix();
        movement(tempRow.get(rand)[0],y,density,getColor); // draw line
        popMatrix();
      }
    }
  }
  return newRow; // return editted row
}

void movement(float x, float y, float density, color c){ // draw a line from the pixel to the center 
  float cx = width/2;
  float cy = height/2;

  float dx = x - cx;
  float dy = y - cy;
  float angle = atan2(dy, dx);
  translate(x,y);
  rotate(angle);
  stroke(c, density);
  line(-lineLength/2,0,lineLength/2,0);
  strokeWeight(1);
  point(lineLength,0);
}

void reset(PImage img){
  image(img, 0, 0);
  threshold = 50;
  grayFactor = 0;
  fill = true;
  avgLine = true;
}

void keyPressed(){
  if(key == '1'){noLoop();}
  if(key == '2'){loop();}
  if(key == '3'){rate = (rate == 30) ? 60 : 30;}
  if(key == '4'){particleDistribution = (particleDistribution == 50) ? 10 : 50;}
  if(key == '5'){density = (density == 20) ? 100 : 20;}
  if(key == '6'){reset(img);}
  if(key == '7'){maxThreshold = (maxThreshold == 180) ? 210 : 180;} //needs to reset() to see FX
}
