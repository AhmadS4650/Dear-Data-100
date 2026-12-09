// Dear Data 100 Project: 100 caffeinated drinks, each drawn as a cup
String[] entries = {
  "Coffee,Needed energy","Tea,Enjoyment","Coffee,Studying","Latte,Sweet craving","Iced Coffee,Relaxing",
  "Tea,Needed energy","Tea,Enjoyment","Coffee,Feeling tired","Iced Coffee,Needed energy","Redbull,Habit",
  "Latte,With lunch","Coffee,Relaxing","Matcha,Studying","Tea,Enjoyment","Latte,Feeling tired",
  "Iced Coffee,With breakfast","Matcha,Sweet craving","Tea,Enjoyment","Latte,Feeling tired","Coffee,With dinner",
  "Matcha,Needed energy","Matcha,Enjoyment","Redbull,Sweet craving","Coffee,Habit","Latte,Studying",
  "Espresso,Needed energy","Coffee,Studying","Tea,Relaxing","Iced Coffee,Needed energy","Latte,With breakfast",
  "Coffee,Needed energy","Redbull,Studying","Matcha,Enjoyment","Coffee,Habit","Tea,With dinner",
  "Espresso,Feeling tired","Iced Coffee,Sweet craving","Coffee,With breakfast","Latte,Relaxing","Tea,Needed energy",
  "Coffee,Studying","Redbull,Feeling tired","Espresso,Habit","Matcha,Relaxing","Iced Coffee,Studying",
  "Coffee,Feeling tired","Tea,Enjoyment","Latte,Enjoyment","Coffee,With lunch","Espresso,Needed energy",
  "Tea,Studying","Redbull,Needed energy","Iced Coffee,Relaxing","Coffee,Habit","Matcha,Needed energy",
  "Latte,Sweet craving","Tea,With breakfast","Coffee,Needed energy","Espresso,Studying","Iced Coffee,With lunch",
  "Coffee,Relaxing","Redbull,Habit","Tea,Feeling tired","Latte,Studying","Coffee,Enjoyment",
  "Matcha,With lunch","Espresso,Feeling tired","Iced Coffee,Enjoyment","Coffee,With dinner","Tea,Relaxing",
  "Redbull,Needed energy","Latte,Feeling tired","Coffee,Studying","Tea,Habit","Iced Coffee,Needed energy",
  "Espresso,With breakfast","Matcha,Studying","Coffee,Feeling tired","Latte,With lunch","Tea,Enjoyment",
  "Redbull,Sweet craving","Coffee,Needed energy","Iced Coffee,Habit","Espresso,Enjoyment","Tea,Needed energy",
  "Latte,Needed energy","Coffee,Studying","Matcha,Feeling tired","Redbull,Studying","Iced Coffee,With breakfast",
  "Coffee,Habit","Tea,Relaxing","Espresso,Studying","Latte,Enjoyment","Coffee,Needed energy",
  "Tea,Feeling tired","Matcha,Sweet craving","Iced Coffee,Feeling tired","Coffee,With lunch","Redbull,Needed energy"
};
String[] types = {"Coffee","Tea","Iced Coffee","Latte","Matcha","Espresso","Redbull"};
String[] reasonNames = {"Needed energy","Studying","Feeling tired","Habit","Enjoyment",
                        "Relaxing","Sweet craving","With breakfast","With lunch","With dinner"};
color[] reasonCols = {#D1495B, #EDAE49, #00798C, #30638E, #66A182,
                      #8E6C8A, #F28F3B, #A3B18A, #6D597A, #355070};

DrinkStack[] stacks;
int left = 80, right = 700, top = 90, bottom = 580, axisMax;

void setup() {
  size(1000, 680);
  float bw = (right - left) / (float) types.length;
  stacks = new DrinkStack[types.length];
  int biggest = 0;
  for (int i = 0; i < types.length; i++) {
    stacks[i] = new DrinkStack(types[i], left + i * bw + bw * 0.15, bw * 0.7);
    biggest = max(biggest, stacks[i].count);
  }
  axisMax = ceil(biggest / 5.0) * 5;   // y-axis rescales to the data
}

void draw() {
  background(250, 244, 235);
  fill(0); textAlign(CENTER); textSize(26);
  text("My 100 Caffeinated Drinks", (left + right) / 2, 40);
  textSize(14);
  text("Dear Data 100 Project: each cup is one drink, coloured by my reason for having it", (left + right) / 2, 64);

  // y-axis gridlines and labels
  for (int i = 0; i <= axisMax; i += 5) {
    float y = map(i, 0, axisMax, bottom, top);
    stroke(220); line(left, y, right, y);
    fill(0); textAlign(RIGHT); textSize(12); text(i, left - 8, y + 4);
  }
  stroke(0); line(left, top, left, bottom); line(left, bottom, right, bottom);

  for (DrinkStack s : stacks) s.display();

  // axis titles
  fill(0); textAlign(CENTER); textSize(14);
  text("Drink", (left + right) / 2, 640);
  pushMatrix(); translate(25, (top + bottom) / 2); rotate(-HALF_PI);
  text("Number of drinks", 0, 0); popMatrix();

  drawLegend();
  for (DrinkStack s : stacks) if (s.hover()) s.tooltip();
}

// METHOD: counts how many entries are of one drink type
int countDrink(String name) {
  int n = 0;
  for (String e : entries) if (split(e, ',')[0].equals(name)) n++;
  return n;
}

color reasonColor(String r) {
  for (int i = 0; i < reasonNames.length; i++) if (reasonNames[i].equals(r)) return reasonCols[i];
  return color(0);
}

// the "picture": a small cup with a handle, drawn in code
void drawCup(float cx, float y, float h, color c) {
  float w = h * 1.2;
  noStroke(); fill(c);
  rect(cx - w / 2, y + h * 0.18, w, h * 0.72, 1, 1, 5, 5);
  noFill(); stroke(c); strokeWeight(2);
  arc(cx + w / 2, y + h * 0.5, h * 0.5, h * 0.4, -HALF_PI, HALF_PI);
  strokeWeight(1);
}

void drawLegend() {
  fill(0); textAlign(LEFT); textSize(15);
  text("Reason for drinking", 740, 105);
  textSize(13);
  for (int i = 0; i < reasonNames.length; i++) {
    float y = 125 + i * 28;
    noStroke(); fill(reasonCols[i]); rect(740, y, 22, 20);
    drawCup(751, y, 20, color(255));
    fill(0); text(reasonNames[i], 772, y + 15);
  }
}

// CLASS: one DrinkStack object per drink type
class DrinkStack {
  String name; int count; float x, w; String[] reasons;

  DrinkStack(String n, float x_, float w_) {
    name = n; x = x_; w = w_;
    count = countDrink(n);
    reasons = new String[count];
    int k = 0;
    for (String e : entries) {
      String[] p = split(e, ',');
      if (p[0].equals(n)) reasons[k++] = p[1];
    }
    reasons = sort(reasons);   // groups the colours into bands
  }

  void display() {
    float u = (bottom - top) / (float) axisMax;   // height of one drink
    for (int i = 0; i < count; i++) {
      float y = bottom - (i + 1) * u;
      fill(reasonColor(reasons[i])); stroke(255); strokeWeight(1);
      rect(x, y, w, u);
      drawCup(x + w / 2, y, u, color(255));
    }
    float topY = bottom - count * u;
    noStroke(); fill(0); textAlign(CENTER); textSize(13);
    text(str(count), x + w / 2, topY - 8);
    text(name, x + w / 2, bottom + 22);
  }

  boolean hover() {
    float h = count * (bottom - top) / (float) axisMax;
    return mouseX > x && mouseX < x + w && mouseY > bottom - h && mouseY < bottom;
  }

  String topReason() {
    String best = ""; int bestN = 0;
    for (String r : reasonNames) {
      int n = 0;
      for (String s : reasons) if (s.equals(r)) n++;
      if (n > bestN) { bestN = n; best = r; }
    }
    return best;
  }

  void tooltip() {
    fill(40); noStroke(); rect(mouseX + 12, mouseY - 44, 190, 46, 6);
    fill(255); textAlign(LEFT); textSize(13);
    text(name + ": " + count + " drinks", mouseX + 22, mouseY - 25);
    text("Top reason: " + topReason(), mouseX + 22, mouseY - 8);
  }
}
