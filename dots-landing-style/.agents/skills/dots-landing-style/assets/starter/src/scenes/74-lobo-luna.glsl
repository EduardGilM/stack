// title: Lobo y luna llena
// Un lobo sobre una roca levanta el hocico y aúlla a la luna llena; las nubes
// pasan por delante de la luna y la niebla se mueve entre los pinos.

float wolf(vec2 q, float s, float howl){
  q /= s;
  float d = sdEllipse(q - vec2(0., .42), vec2(.30, .12));
  d = smin(d, sdEllipse(q - vec2(.22, .50), vec2(.12, .15)), .06);                // chest
  d = min(d, sdSeg(q, vec2(-.20, .38), vec2(-.22, 0.)) - .03);                    // hind legs
  d = min(d, sdSeg(q, vec2(-.13, .38), vec2(-.12, 0.)) - .028);
  d = min(d, sdSeg(q, vec2(.20, .40), vec2(.22, 0.)) - .028);                     // front legs
  d = min(d, sdSeg(q, vec2(.27, .40), vec2(.29, 0.)) - .028);
  d = smin(d, sdSeg(q, vec2(-.28, .44), vec2(-.46, .22)) - .045, .04);            // bushy tail
  // neck and head rise as it howls
  float a = mix(.5, 1.25, howl);
  vec2 n0 = vec2(.26, .58);
  vec2 n1 = n0 + .2*vec2(cos(a), sin(a));
  d = smin(d, sdSeg(q, n0, n1) - .07, .05);
  vec2 dir = vec2(cos(a - .35), sin(a - .35));
  d = smin(d, sdSeg(q, n1, n1 + dir*.17) - .035, .03);                             // snout
  vec2 back = vec2(-dir.y, dir.x);
  d = min(d, sdSeg(q, n1 - dir*.02 + back*.05, n1 - dir*.06 + back*.13) - .022);  // ear
  return d*s;
}

vec3 scene(vec2 p, float t, vec2 cell){
  vec3 col = mix(vec3(.10, .16, .30), vec3(.02, .04, .10), smoothstep(.2, 1., p.y));
  vec2 mc = vec2(uAspect*.18, .68);
  float md = length(p - mc);
  col += vec3(.45, .55, .75) * exp(-md*4.) * .45;                          // halo
  float crater = fbm((p - mc)*14.);
  vec3 moon = vec3(.92, .93, .88) * (.85 + .2*crater);
  col = mix(col, moon, smoothstep(.135, .128, md));
  col += sparkle(cell, t, .03, 1.5) * vec3(.8, .85, 1.) * smoothstep(.2, .3, md) * smoothstep(.45, .7, p.y) * .7;

  // clouds drifting across the moon, lit at their edges
  float cl = fbm(vec2(p.x*1.6 - t*.025, p.y*4.5));
  float cm = smoothstep(.52, .70, cl) * smoothstep(.4, .7, p.y);
  vec3 cloud = mix(vec3(.10, .13, .22), vec3(.55, .60, .72), exp(-md*3.5));
  col = mix(col, cloud, cm*.85);

  // layers of pines with mist between them
  for (int i = 0; i < 3; i++){
    float fi = float(i);
    float base = .40 - fi*.09;
    float x = p.x*(5. + fi*3.) + fi*13.;
    float tri = abs(fract(x) - .5)*2.;
    float h = base + (.10 + .08*hash11(floor(x) + fi*7.)) * (1. - tri) + .01*noise(vec2(x*8., fi));
    vec3 c = mix(vec3(.16, .22, .34), vec3(.03, .05, .10), fi/2.);
    col = mix(col, c, smoothstep(h + .005, h - .005, p.y));
    float mist = fbm(vec2(p.x*2. + t*.03*(fi + 1.), p.y*6. + fi*4.));
    col = mix(col, vec3(.35, .42, .58), smoothstep(.5, .8, mist) * smoothstep(base + .1, base - .05, p.y) * (.35 - fi*.08));
  }

  // rocky outcrop and the wolf on top
  vec2 rq = p - vec2(-uAspect*.2, 0.);
  float rock = sdEllipse(rq - vec2(.05, .02), vec2(.42, .28)) + .03*(fbm(rq*8.) - .5);
  rock = min(rock, sdEllipse(rq - vec2(.3, .0), vec2(.3, .18)));
  vec3 sil = vec3(.02, .03, .06);
  col = mix(col, sil + vec3(.08, .1, .16)*smoothstep(-.03, .0, rock)*smoothstep(.1, .3, rq.x + rq.y), smoothstep(.004, -.004, rock));
  // howl now and then: head rises, holds, lowers
  float c = fract(t/14.);
  float howl = smoothstep(.1, .2, c) * (1. - smoothstep(.55, .7, c));
  float d = wolf(rq - vec2(-.05, .29), .3, howl);
  col = mix(col, sil, smoothstep(.003, -.003, d));
  col += vec3(.25, .3, .45) * smoothstep(.006, .0, abs(d + .003)) * step(0., p.x - rq.x - .0) * .5;   // moonlit rim
  return col;
}
