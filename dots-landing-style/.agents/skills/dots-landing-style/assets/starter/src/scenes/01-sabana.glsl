// title: Sabana al atardecer
// Sol poniente que respira, calima sobre el horizonte, acacias, una manada de
// jirafas cruzando lentamente y bandadas de pájaros.

float acacia(vec2 p, vec2 base, float s){
  p = (p - base) / s;
  float trunk = sdSeg(p, vec2(0.), vec2(.02, .55)) - .025;
  trunk = min(trunk, sdSeg(p, vec2(.01, .35), vec2(-.18, .58)) - .018);
  trunk = min(trunk, sdSeg(p, vec2(.015, .4), vec2(.2, .6)) - .018);
  float crown = sdEllipse(p - vec2(0., .64), vec2(.55, .09));
  crown += (noise(p*18.) - .5)*.05;
  return min(trunk, crown) * s;
}

float giraffe(vec2 p, float s, float walk){
  p /= s;
  float body = sdEllipse(p - vec2(0., .55), vec2(.22, .1));
  float neck = sdSeg(p, vec2(.15, .58), vec2(.3, 1.)) - .045;
  float head = sdEllipse(p - vec2(.35, 1.), vec2(.08, .035));
  float legs = 1e3;
  for (int i = 0; i < 4; i++){
    float fi = float(i);
    float x = (i < 2 ? -.15 : .14) + (mod(fi, 2.) - .5)*.06;
    float sw = sin(walk + fi*1.7)*.05;
    legs = min(legs, sdSeg(p, vec2(x, .5), vec2(x + sw, 0.)) - .018);
  }
  return min(min(body, neck), min(head, legs)) * s;
}

vec3 scene(vec2 p, float t, vec2 cell){
  float hz = .32;
  // sky gradient
  vec3 sky = mix(vec3(.98, .55, .22), vec3(.32, .12, .30), smoothstep(hz, 1., p.y));
  sky = mix(sky, vec3(1., .78, .4), exp(-abs(p.y - hz)*9.)*.6);
  // sun
  vec2 sunP = vec2(-.25, hz + .16);
  float sd = length(p - sunP);
  float pulse = .02*sin(t*.8);
  sky = mix(sky, vec3(1., .86, .5), 1. - smoothstep(.14 + pulse, .15 + pulse, sd));
  sky += vec3(1., .6, .2) * exp(-sd*5.) * .35;
  // sun bands (classic savanna stripes) drifting up
  float band = step(.5, fract((p.y - t*.01)*38.));
  sky = mix(sky, sky*.7, band * step(sd, .15) * smoothstep(hz + .17, hz + .02, p.y));
  // clouds drifting
  float cl = fbm(vec2(p.x*2. + t*.02, p.y*7.));
  sky = mix(sky, vec3(.55, .2, .3), smoothstep(.62, .75, cl) * smoothstep(.5, .75, p.y) * .7);

  vec3 col = sky;

  // heat shimmer distorts things near the horizon
  vec2 q = p;
  q.x += sin(p.y*90. + t*4.) * .004 * smoothstep(hz + .15, hz, p.y);

  // distant hills
  float hills = hz + .03 + .03*fbm(vec2(q.x*1.5, 1.));
  col = mix(col, vec3(.55, .22, .2), step(q.y, hills));

  // ground
  if (q.y < hz){
    float g = fbm(vec2(q.x*6., q.y*30.));
    col = mix(vec3(.45, .2, .1), vec3(.75, .45, .18), g);
    col *= mix(.55, 1., q.y/hz);
    // wind ripples in the grass
    float wind = sin(q.x*12. - t*1.5 + q.y*40.)*.5 + .5;
    col += vec3(.12, .08, .02) * wind * smoothstep(0., hz, q.y);
  }

  // silhouettes
  vec3 sil = vec3(.12, .04, .07);
  float d = acacia(q, vec2(.55, hz - .03), .32);
  d = min(d, acacia(q, vec2(-.75, hz - .01), .22));
  d = min(d, acacia(q, vec2(1.05, hz - .02), .18));

  // giraffes walk right to left and loop
  float span = uAspect + .8;
  for (int i = 0; i < 3; i++){
    float fi = float(i);
    float x = uAspect*.5 + .4 - mod(t*.025 + fi*.17, span);
    float s = .2 - fi*.03;
    d = min(d, giraffe(vec2(-(q.x - x), q.y - (hz - .015)), s, t*2.2 + fi));
  }
  col = mix(col, sil, fill(d));

  // birds
  for (int i = 0; i < 7; i++){
    float fi = float(i);
    vec2 bp = vec2(mod(t*.05 + fi*.06, uAspect + .6) - uAspect*.5 - .3 + fi*.02,
                   .7 + .05*sin(fi*2.3) + .01*sin(t + fi));
    vec2 r = p - bp;
    float flap = .4*sin(t*7. + fi);
    float b = min(sdSeg(r, vec2(0.), vec2(-.018, .012 + flap*.02)),
                  sdSeg(r, vec2(0.), vec2(.018, .012 + flap*.02))) - .003;
    col = mix(col, sil, fill(b));
  }

  col += sparkle(cell, t, .02, 2.) * vec3(1., .8, .5) * step(.55, p.y) * .6;
  return col;
}
