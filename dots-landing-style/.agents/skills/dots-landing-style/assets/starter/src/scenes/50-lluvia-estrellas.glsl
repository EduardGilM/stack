// title: Lluvia de estrellas
// Bajo la Vía Láctea caen estrellas fugaces cada pocos segundos sobre las
// montañas; el lago en calma lo refleja todo y las estrellas titilan.

float ridgeH(float x, float s, float o){
  float a = 1. - abs(2.*noise(vec2(x*s + o, o)) - 1.);
  float b = 1. - abs(2.*noise(vec2(x*s*2.3 + o, o + 5.)) - 1.);
  return pow(.65*a + .35*b, 1.6);
}

vec3 meteors(vec2 p, float t){
  vec3 acc = vec3(0.);
  for (int i = 0; i < 4; i++){
    float fi = float(i);
    float P = 6. + fi*2.7;
    float ph = t + fi*2.3;
    float cyc = floor(ph/P);
    float lt = ph - cyc*P;
    float dur = 1.3;
    if (lt < dur){
      float pr = lt/dur;
      vec2 st = vec2((hash11(cyc*13.1 + fi) - .5)*uAspect*.8, .72 + .22*hash11(cyc*7.7 + fi));
      vec2 dir = normalize(vec2(-1. + hash11(cyc*3.3 + fi)*.6, -.6));
      vec2 head = st + dir*.45*pr;
      float tail = .2*min(1., pr*3.);
      float d = sdSeg(p, head - dir*tail, head);
      float along = clamp(dot(head - p, dir)/max(tail, .001), 0., 1.);
      acc += vec3(.85, .92, 1.) * smoothstep(.007, .0, d) * (1. - along) * sin(pr*PI) * 1.4;
    }
  }
  return acc;
}

vec3 above(vec2 p, float t, vec2 cell, float hz){
  vec3 col = mix(vec3(.12, .10, .22), vec3(.01, .02, .06), smoothstep(hz, .85, p.y));
  col += vec3(.25, .12, .25) * exp(-(p.y - hz)*7.) * .4;
  // the Milky Way: a soft band with dark dust lanes
  vec2 m = rot(-.55) * (p - vec2(.1, .62));
  float band = exp(-pow(m.y/.15, 2.));
  float dust = fbm(m*vec2(3., 8.) + vec2(t*.003, 0.));
  float lanes = smoothstep(.5, .7, fbm(m*vec2(4., 14.) + 5.));
  col += mix(vec3(.45, .42, .62), vec3(.85, .75, .62), exp(-pow(m.y/.05, 2.))) * band * (.25 + .5*dust) * (1. - .7*lanes);
  float star = step(.985 - .02*band, hash12(cell)) * (.35 + .65*hash12(cell + 1.));
  star *= .6 + .4*sin(t*(1. + 2.*hash12(cell + 4.)) + hash12(cell)*30.);
  col += vec3(.9, .9, 1.) * star;
  col += meteors(p, t);

  float r1 = hz + .03 + .28*ridgeH(p.x, 1.6, 2.);
  col = mix(col, vec3(.13, .13, .25) + vec3(.1, .1, .14)*smoothstep(.03, .0, r1 - p.y), smoothstep(.004, -.004, p.y - r1));
  float r2 = hz + .01 + .13*ridgeH(p.x, 2.6, 7.);
  col = mix(col, vec3(.04, .05, .10), smoothstep(.004, -.004, p.y - r2));
  return col;
}

vec3 scene(vec2 p, float t, vec2 cell){
  float hz = .27;
  if (p.y >= hz) return above(p, t, cell, hz);
  float depth = hz - p.y;
  vec2 r = vec2(p.x + .004*sin(p.y*180. + t)*(.3 + depth*3.), 2.*hz - p.y);
  vec3 col = above(r, t, cell + vec2(0., 37.), hz) * .55;
  col = mix(col, vec3(.01, .02, .05), smoothstep(0., .27, depth)*.5);
  return col;
}
