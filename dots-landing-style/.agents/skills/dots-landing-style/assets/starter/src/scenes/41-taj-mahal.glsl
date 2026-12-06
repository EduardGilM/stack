// title: Taj Mahal al amanecer
// Amanece tras el Taj Mahal: el cielo se tiñe de rosa, la bruma se desliza por
// los jardines, el estanque refleja el mausoleo con ondas lentas y cruzan pájaros.

float tajSd(vec2 q){
  float d = sdBox(q - vec2(0., .015), vec2(.46, .015));                 // plinth
  d = min(d, sdBox(q - vec2(0., .13), vec2(.15, .10)));                 // main hall
  d = min(d, sdBox(q - vec2(0., .245), vec2(.065, .02)));               // drum
  d = min(d, sdCircle(q - vec2(0., .32), .082));                         // onion dome
  d = smin(d, sdEllipse(q - vec2(0., .405), vec2(.016, .03)), .018);     // pointed crown
  d = min(d, sdSeg(q, vec2(0., .42), vec2(0., .46)) - .004);            // finial
  for (int i = -1; i <= 1; i += 2){
    float s = float(i);
    d = min(d, sdCircle(q - vec2(s*.105, .255), .03));      // chhatris
    d = min(d, sdBox(q - vec2(s*.105, .228), vec2(.032, .01)));
    d = min(d, sdBox(q - vec2(s*.33, .14), vec2(.011 - q.y*.008, .14))); // minarets
    d = min(d, sdEllipse(q - vec2(s*.33, .29), vec2(.018, .02)));
  }
  return d;
}

float niches(vec2 q){
  float d = min(sdBox(q - vec2(0., .085), vec2(.042, .055)), sdCircle(q - vec2(0., .14), .042));
  for (int i = -1; i <= 1; i += 2){
    float s = float(i);
    d = min(d, min(sdBox(q - vec2(s*.1, .07), vec2(.022, .03)), sdCircle(q - vec2(s*.1, .1), .022)));
    d = min(d, min(sdBox(q - vec2(s*.1, .16), vec2(.022, .025)), sdCircle(q - vec2(s*.1, .185), .022)));
  }
  return d;
}

vec3 above(vec2 p, float t){
  float hz = .34;
  float sy = clamp((p.y - hz)/(1. - hz), 0., 1.);
  vec3 sky = mix(vec3(1., .74, .62), vec3(.36, .36, .62), smoothstep(0., .9, sy));
  vec2 sunP = vec2(.42, hz + .05 + .03*sin(t*.02));
  float sd = length((p - sunP)*vec2(1., 1.2));
  sky += vec3(1., .62, .45) * exp(-sd*3.5) * .45;
  sky = mix(sky, vec3(1., .94, .82), smoothstep(.045, .03, sd));
  float cl = fbm(vec2(p.x*1.4 + t*.012, p.y*5.));
  sky = mix(sky, vec3(1., .78, .76), smoothstep(.55, .8, cl) * .35 * smoothstep(hz + .08, .8, p.y));
  vec3 col = sky;

  // distant tree line on both sides
  float trees = hz + .012 + .025*fbm(vec2(p.x*7., 3.));
  col = mix(col, vec3(.42, .36, .48), smoothstep(trees + .006, trees - .006, p.y));

  vec2 q = p - vec2(0., hz);
  float d = tajSd(q);
  vec3 marble = mix(vec3(.80, .62, .70), vec3(1., .88, .78), smoothstep(-.25, .3, q.x));
  marble *= .86 + .16*smoothstep(0., .45, q.y);
  marble *= 1. - .35*smoothstep(.006, -.004, niches(q));
  col = mix(col, marble, smoothstep(.004, -.004, d));

  return mix(col, vec3(1., .86, .82), .06);   // morning haze
}

vec3 scene(vec2 p, float t, vec2 cell){
  float hz = .34;
  vec3 col;
  if (p.y >= hz){
    col = above(p, t);
  } else {
    float depth = hz - p.y;
    float w = .1 + depth*1.5;              // pond widens toward the viewer
    float edge = abs(p.x) - w;
    vec2 r = vec2(p.x + .006*sin(p.y*150. + t*1.2)*(.3 + depth*3.), 2.*hz - p.y);
    vec3 refl = above(r, t) * vec3(.82, .82, .92);
    refl = mix(refl, vec3(.45, .45, .62), smoothstep(0., .35, depth)*.35);
    refl += sparkle(cell, t, .06, 2.5) * exp(-abs(p.x - .42)*5.) * .5;
    vec3 stone = vec3(.86, .76, .74);
    vec3 garden = mix(vec3(.55, .55, .58), vec3(.25, .32, .32), smoothstep(0., .3, depth));
    garden += (fbm(vec2(p.x*9., p.y*35.)) - .5)*.12;
    float rim = .025 + depth*.12;
    col = mix(refl, stone, smoothstep(-.004, .004, edge));
    col = mix(col, garden, smoothstep(rim - .004, rim + .004, edge));
    // rows of cypress tips along the garden, softened by haze
    float cyp = smoothstep(.55, .75, noise(vec2(p.x*(18. - depth*20.), p.y*50.)));
    col = mix(col, vec3(.2, .28, .27), cyp * smoothstep(rim + .02, rim + .06, edge) * .5);
  }

  // mist drifting low over the gardens and the water
  float mist = smoothstep(.4, .8, fbm(vec2(p.x*2. - t*.02, p.y*9. + t*.01)));
  col = mix(col, vec3(1., .88, .86), mist * exp(-abs(p.y - hz)*14.) * .4);

  // birds crossing the dawn sky
  for (int i = 0; i < 6; i++){
    float fi = float(i);
    vec2 bp = vec2(mod(t*.035 + fi*.05, uAspect + .8) - uAspect*.5 - .4 + fi*.03,
                   .72 + .04*sin(fi*2.1) + .008*sin(t*.7 + fi));
    vec2 b = p - bp;
    float flap = sin(t*5. + fi*1.3);
    float d = min(sdSeg(b, vec2(0.), vec2(-.014, .008 + flap*.007)),
                  sdSeg(b, vec2(0.), vec2(.014, .008 + flap*.007))) - .0025;
    col = mix(col, vec3(.35, .28, .38), smoothstep(.003, -.002, d) * .9);
  }
  return col;
}
