#import "../template.typ": *

= Visibility queries on terrains <chap:visibility>

#minitoc(suboutline(depth: 1, indent: 0pt), youtube: "https://youtu.be/3HYlBogztOU")

Several applications using terrains involve _visibility queries_, ie given a viewpoint, which area of the surrounding terrain is visible?
Examples of such applications are many: optimal position of telecommunication towers, path planning for hiking (to ensure the nicest views), estimation of the view for scenic drives, estimation of visual damage when trees in a forest are cut, etc.
There are also several related problems.
Two closely related examples are the estimation of shadows (position of the sun continually varies, also with seasons) and the calculation of the solar irradiance (how much sunlight will a certain area have per day/week).
These can be used to estimate the photovoltaic potential (where can we best install solar panels?), for estimating where snow will accumulate in mountains, or for estimating the temperature of the ground (necessary for climate modelling), among other applications.



When referring to visibility problems in terrains, we address the following three fundamental problems:
/ line-of-sight (LoS): given a viewpoint $v$ and another point $q$, does $v$ see $q$ (and vice-versa)? Or, in other words, does the segment $v q$ intersect the terrain? The result is either True or False. (@fig:overview_los)
/ viewshed: given a viewpoint $v$, which area of the surrounding terrain is visible? The result is a polygon (potentially disconnected) showing the locations and extent of what is visible from $v$. Usually the extent is limited to a certain "horizon", or radius of visibility. If the terrain is formed of different objects (eg buildings), an object is either visible or not (simple case), or parts of objects can be visible (more complex). (@fig:overview_viewshed)
/ sky-view factor (SVF): given a viewpoint $v$, the SVF is the portion of the sky that is visible from $v$, ie the part of the sky hemisphere that is not obstructed by the surrounding terrain (and the objects on it, such as buildings and trees). (@fig:overview_svf)

#notefigure(
  image("figs/overview_los.pdf", width: 100%), 
  caption: [Line-of-sight between $v$ and $q$; $q$ is not visible.], 
  // placement: none,
) <fig:overview_los>

#notefigure(
  image("figs/overview_viewshed.pdf", width: 100%), 
  caption: [The viewshed at the location marked with a red star (green = visible; maximum view distance (dark grey) is set to #qty("15", "km")).], 
  dy: 100pt,
) <fig:overview_viewshed>

#notefigure(
  image("figs/flatiron_fishview_ideal.jpg", width: 100%), 
  caption: [A fisheye view looking straight up: every direction of the sky visible from the camera position appears in the image, which is essentially what a sky-view factor measures. Adapted from a photo by Autopilot, remapped by Peter Wieden (CC BY-SA 3.0), via Wikimedia Commons.], 
  dy: 200pt,
) <fig:overview_svf>

      
Observe that for all these problems, the viewpoint can either be directly on the terrain (at relative elevation #qty("0", "m")) or at a given height (#qty("2", "m") for a human, or #qty("30", "m") for a telecommunication tower).

We discuss in this chapter the general problem of visibility as defined in computer graphics, and then discuss how terrains, being 2.5D surfaces, simplify the problem. 


// #pagebreak()
== #flex-heading[General problem][The general visibility problem]

Rendering is the process of generating (2D) images from 2D or 3D scenes. #index[rendering] 
As shown in @fig:Ray_trace_diagram, it involves projecting the (3D) objects in a scene to an image (say $800 times 800$ pixels) and assigning one colour to each pixel.
In the simplest case the colour assigned is that of the closest object, but to obtain photorealistic images, lighting, shading, and other physics-based functions are often applied (however this goes beyond the scope of this book).
#notefigure(
  image("./figs/Ray_trace_diagram.pdf", width: 100%),
  caption: [Ray tracing builds the image pixel-by-pixel by extending rays into the scene. (Figure from #link("https://commons.wikimedia.org/wiki/File:Ray_trace_diagram.svg")[Wikipedia])],
) <fig:Ray_trace_diagram>

#index[ray casting] #note[ray casting]
_Ray casting_ is used for each pixel: a ray is defined between the viewpoint $v$ and the centre of the pixel, and the closest object in the scene must be found.
The main issue involves finding that closest object, and especially discarding the other objects lying behind it (an operation usually called hidden-surface determination/removal).
#index[hidden-surface determination]#note[hidden-surface determination]
@fig:zbuffer shows the idea for 2 objects ($O_1$ and $O_2$).
Observe that objects can _partially_ be hidden by others, and that the value of the pixel should always contain the closest object at that location.
#notefigure(
  image("./figs/zbuffer.pdf", width: 100%),
  caption: [Two planar objects $O_1$ and $O_2$ are partially overlapping when viewed from $v$.],
  placement: top,
) <fig:zbuffer>

One often used algorithm for solving the hidden-surface determination is the _depth-sort method_.
Its main idea is to define a coordinate reference system with $x$ and $y$ on the viewing plane, and $z$ perpendicular to it.
The objects are first sorted according to their maximal $z$-values, and the objects are drawn on the viewing plane from the furthest to the closest.
The value of a given pixel could therefore be redrawn several times, but its value will contain the colour of the closest object.
The algorithm assumes that all objects are planar polygons, which is for the case of terrains not an issue.
Observe that this algorithm is often referred to as the _painter's algorithm_ since it mimics the way one would draw a scene: details in the foreground are drawn "over" the background.

It should be noticed that it is possible that objects cannot be strictly $z$-ordered since their $z$-values can overlap.
@fig:depthsort_issues shows one example: the object $O_2$ from @fig:zbuffer was slightly rotated and now part of it is in front of $O_1$ and part of it is behind.
#notefigure(
  image("./figs/depthsort_issues.pdf", width: 100%),
  caption: [Part of $O_2$ is behind $O_1$ and part is in front.],
  dy:250pt,
) <fig:depthsort_issues>
The solution to this is to decompose one of the objects by the plane of the other, and to process all the parts as different objects.

An efficient implementation of the depth-sort algorithm requires indexing the objects in the scene, and for this BSP-trees are commonly used.
#note[BSP-tree: binary space partitioning]
A depth order for the scene can now be obtained by a traversal of the BSP tree.


== Visibility in terrains

For 2.5D terrains, the visibility problem is simplified because:
  1. cells are simple polygons, usually triangles or squares;
  2. we can sort those cells from closest to farthest;
  3. we can convert the problem to a 2D one (because a terrain is a 2.5D surface).
  
We can then exploit the connectivity and adjacency between the 2D cells forming a terrain to minimise the number of objects to test (for intersections and for hidden-surface determination).

=== Visibility in grids

Solving visibility queries in grids is simpler than with triangles since the topology of the grid is implied (we have direct access to the neighbours of a given cell), and because grid cells are usually small we can assume that a grid cell is visible (or not) if its centre is visible (or not).
The same assumption is tricky for triangles, since these can be large; in practice it is often assumed that a triangle is visible if its 3 vertices are visible, but this varies per implementation.

We describe below how both LoS, viewshed, and SVF queries can be implemented for grids; the same principles could be applied to TINs with minor modifications.


=== Visibility in TINs

The depth-sort (painter's) algorithm described above draws the triangles from the furthest to the closest, which assumes that they can be put in such an order.
For arbitrary triangles, this is not always possible.
@fig:acyclicity shows the simplest example, seen from above with the viewpoint $v$ in the middle: each of the 3 triangles is partly in front of the next one, like 3 playing cards laid in a circle where each card rests on the next.
This is called a _cycle_: as in the game rock-paper-scissors, there is no winner, ie no triangle is the furthest one and can be drawn first.
The only way out is to _decompose_ one of the triangles, ie to cut it into 2 pieces (as for $O_2$ in @fig:depthsort_issues), after which the pieces can be sorted.
For a whole TIN, this requires indexing and sorting the triangles with a BSP-tree and cutting some of them, which is complex and slow.
#notefigure(
  image("./figs/acyclicity.pdf", width: 100%),
  caption: [Seen from above, with the viewpoint $v$ in the middle: the 3 triangles $tau_1$, $tau_2$, and $tau_3$ form a cycle (each is partly in front of the next one), and it is not possible to sort them from furthest to closest without decomposing them.],
  dy: -100pt,
) <fig:acyclicity>

However, it has been proven that Delaunay triangulations are _acyclic_ for any fixed viewpoint, ie such cycles never occur.
Wherever $v$ is, the triangles of a DT can always be sorted from the closest to the furthest (see @fig:ordering_triangles), and no triangle ever needs to be cut.
If a TIN is not a DT, it can thus first be retriangulated as a DT, using the same vertices; observe however that this slightly modifies the surface, since the elevation of a location is then interpolated in a different triangle.
#notefigure(
  image("./figs/ordering_triangles.pdf", width: 100%),
  caption: [The triangles in a DT can be ordered in an in-front/behind manner when viewed from a viewpoint.],
) <fig:ordering_triangles>
Therefore, to obtain the triangles intersecting a ray coming out of a viewpoint (ordered from the closest to farthest), it suffices to modify slightly the point location algorithm from @sec:dtwalk.
This operation can be performed in 2D, by projecting the triangles of the TIN to the $x y$-plane.

This means that visibility queries in TINs---like in grids---are greatly simplified compared to the general case where the ordering of objects is the main difficulty (and handling overlapping objects like in @fig:depthsort_issues).



== Line-of-sight
A LoS query, between a viewpoint $v$ and another point $q$, implies reconstructing the profile of the terrain along the vertical projection of $v q$ (let us call it $v q_"xy"$).
It then suffices to follow $v q$ and verify whether the elevation at any ($x,y$) location along the profile is higher than that of $v q$.
As shown in @fig:los, 
since the terrain is discretised into grid cells, there are 2 options to reconstruct the profile between $v$ and $q$:
+ identify all the cells intersected by $v q_"xy"$, and assign the centre of each cell by projecting it to the terrain profile. This is what is done in @fig:los.
+ consider the edges of the cells, collect all the edges that are intersected by $v q_"xy"$, and linearly interpolate the elevations. This is far more expensive to compute, and therefore less used in practice.

The algorithm is thus as follows.
Start at $v$, and for each pixel $c$ encountered along $v q_"xy"$, verify whether the elevation value of $v q$ at that location is higher than the elevation of $c$.
If it is, then continue to the next pixel; if not, then there is an intersection and thus the visibility is False.
If the pixel containing $q$ is reached without detecting an intersection, then the visibility is True.

#place(float: true, auto,
  wideblock[
    #figure(
      image("./figs/los.pdf", width: 100%),
      caption: [Line-of-sight between $v$ and $q$. Observe that along the profile, the points with elevation are not equally spaced.],
      placement: auto,
    ) <fig:los>
  ]
)

#place(float: true, auto,
  wideblock[
    #figure(
      image("./figs/viewshed.pdf", width: 100%),
      caption: [Viewshed for the point $v$; the blue circle is the radius of the horizon (#qty("5000", "m") in this case).],
      placement: auto,
    ) <fig:viewshed>
  ]
)

== Viewshed
As shown in @fig:viewshed, computing the viewshed from a single viewpoint $v$ implies that the LoS between $v$ and the centre of each pixel in a given radius is tested. 
The result of a viewshed is a binary grid; in @fig:overview_viewshed, True/visible pixels are green, and False/invisible ones are dark grey.

While this brute-force approach will work, several redundant computations will be made, since several of the rays from $v$ will intersect the same grid cells.
Furthermore, depending on the resolution, the number of cells in a #qty("5", "km") radius (a reasonable value where humans can see) can become _very_ large.
As an example, with the AHN gridded version (#qty("50", "cm") resolution), this means about 314 million queries ($pi times (5000/0.5)^2$).

One alternative solution is shown in @fig:viewshed\b: it involves sampling the grid cells intersecting the border of the visible circle (obtaining several centres $q_i$), and computing the visibility of each of the cells along the line segment $v q_i$ as we 'walk' from $v$.
Observe that, along $v q_i$, it is possible that a point far from $v$ is visible, while several closer points are not; @fig:viewshed\c gives an example.

One solution involves using so-called _tangents_.
A tangent is the line of sight from $v$ that just touches (grazes) the highest obstacle seen so far along the ray.
Since it always starts at $v$, it can be stored as a single value: its slope, ie the difference in elevation between the obstacle and $v$ divided by their horizontal distance.
Comparing a cell with the tangent thus means comparing 2 slopes: that of the line from $v$ to the top of the cell, and that of the tangent.
The current tangent $t_"cur"$ is first initialised as a vector pointing downwards.
Then, starting at $v$, we walk along the ray $v q_i$, and for each cell intersected its elevation $z$ is compared to the elevation of $t_"cur"$ at that location.
If $z$ is lower, then the cell is invisible.
If $z$ is higher, then the cell is visible and $t_"cur"$ is updated with a new tangent using the current elevation.
In other words, the tangent can only be raised along the ray, and a cell is visible if and only if it rises above all the cells between it and $v$.
@fig:viewshed\c shows the successive tangents obtained along one ray, and @fig:viewshed_tangent_steps details the algorithm step by step.

#place(float: true, auto,
  wideblock[
    #figure(
      image("./figs/viewshed_tangent_steps.pdf", width: 100%),
      caption: [The tangent algorithm along one ray, step by step. Walking away from $v$, each cell is compared with the current tangent $t_"cur"$ (green), which starts pointing downwards *(a)*: a cell that rises above $t_"cur"$ is visible (white) and $t_"cur"$ is raised to pass through it (the previous tangent is dashed); a cell below $t_"cur"$ is invisible (grey) and $t_"cur"$ is kept. Observe in *(f)* that cells far from $v$ can be visible even if several closer cells are not.],
      placement: auto,
    ) <fig:viewshed_tangent_steps>
  ]
)

Viewsheds with several viewpoints $v_i$ are also very useful, think for instance of obtaining the viewshed along a road.
This can be computed by sampling the road at every #qty("50", "m") and computing the viewsheds from each of the points. 
Each viewshed yields a binary grid, and it suffices to use a map algebra operator to combine the results into one grid (if one cell is visible from any viewpoint, then it is visible).


== Sky-view factor <sec:svf>

#index[sky-view factor]

The sky-view factor (SVF) is the fraction of the sky that is visible from a given location $v$ on the ground (usually at the surface itself, or at pedestrian height, #qty("2", "m")).
It depends on the height and locations of the obstacles (eg buildings, trees, etc.) in the surroundings of $v$.
#note[SVF is value in range [0,1]]
The result is a normalised value between 0 (the sky is completely hidden) and 1 (the entire sky hemisphere is visible).

The SVF is not only a geometric indicator: under the assumption that the sky brightness is approximately uniform, it is a proxy for the amount of diffuse sky radiation that a location receives, which explains its use in many applications.
It is for instance used in urban climatology to quantify how open a street or a courtyard is (it correlates with the urban heat island effect in cities), to estimate the formation of frost on roads, or to estimate the availability of GPS signals in urban areas.
It is also a useful terrain visualisation technique, as we explain in @chap:vis, since the SVF does not depend on any light direction, it does not suffer from the relief inversion that affects hillshading (see @sec:vis-hillshading).

The SVF can be computed in different ways: from fisheye images, from a digital terrain model, or from point clouds (where the full 3D geometry is considered, since the 2.5D assumption no longer holds).


=== Fisheye images

As shown in @fig:fisheye_images_svf, a fisheye image captures the entire sky hemisphere in a single image: the centre of the image corresponds to the zenith, and its border to the horizon.
To compute the SVF, the pixels of the image are first classified as sky or as obstruction.
The image cannot however simply be counted as-is: because the hemisphere is projected onto the plane of the image, the pixels close to the border (near the horizon) represent a larger part of the sky than those close to the centre.
The image is therefore divided into concentric rings and sectors (@fig:fisheye_images_svf\c), each sky pixel is weighted by the solid angle of its cell, and the SVF is the ratio of the weighted sky to the weighted whole.
This method is common in urban climatology and in forestry, but it captures the sky at only one location, while a terrain model (or a point cloud) allows computing the SVF everywhere at once.

#place(float: true, auto,
  wideblock[
    #subfigure(
      figure(image("figs/flatiron_fishview_ideal.jpg", width: 80%), caption: []),
      figure(image("figs/flatiron_fishview_svf.svg", width: 80%), caption: []),
      figure(image("figs/flatiron_fishview_subdivision.svg", width: 80%), caption: []),
      columns: (1fr, 1fr, 1fr),
      caption: [*(a)* Fisheye image showing the entire sky hemisphere (same image as @fig:overview_svf); *(b)* the pixels are classified as sky or as obstruction, and the SVF is computed from the sky pixels; in this case the SVF value is about 0.6, ie 60% of the sky hemisphere is unobstructed; *(c)* the image is divided into concentric rings and sectors; the cells towards the border (close to the horizon) are larger and represent a larger solid angle, and each sky cell is weighted by the solid angle that it represents.
      ],
      placement: auto,
      label: <fig:fisheye_images_svf>,
    )
  ]
)


=== Gridded terrains

The SVF can also be computed from a gridded terrain, using the same principles as the viewshed.
For each of the $n$ directions (azimuths) equally spaced around $v$, we 'walk' along the ray starting at $v$ up to a maximum distance $R$ (the search radius), and we store the vertical elevation angle $gamma_i$ of the horizon, ie the maximal angle under which the terrain is seen along that direction.
Observe that this is exactly the tangent algorithm described above, except that instead of comparing each cell to the current tangent, we simply keep the largest angle encountered.
The sky visible from $v$ is the portion of the hemisphere lying above the horizon.
Contrary to the fisheye method, no projection (and no tessellation of the sky) is needed: because a terrain is a 2.5D surface, a direction of the sky is visible from $v$ if and only if its elevation angle is larger than the horizon elevation angle $gamma_i$ of its azimuth.
The contribution of each sector can therefore be computed analytically, and only $n$ angles need to be stored.
Observe that the 2 methods are closely related: in a fisheye image, the horizon elevation angle $gamma_i$ of a direction is how far the obstacles reach from the border of the image (the horizon, #qty("0", "deg")) towards its centre (the zenith, #qty("90", "deg")), and the $n$ angles computed from a terrain could thus be drawn as a fisheye image with $n$ sectors.

#place(float: true, auto,
  wideblock[
    #subfigure(
      figure(image("figs/svf_profile.pdf", width: 90%), caption: []), <fig:svf_profile>,
      figure(image("figs/svf_hemisphere.pdf", width: 80%), caption: []), <fig:svf_hemisphere>,
      columns: (1fr, 1fr),
      caption: [Sky-view factor computation. *(a)* Profile of a scene with obstacles on both sides of the viewpoint $v$: in a given direction, the horizon elevation angle $gamma_i$ is the angle above the horizontal (dashed) at which the line of sight is tangent to the horizon (here the rooftops). *(b)* The same scene in 3D with the $n = 8$ azimuths along which the horizon elevation angle $gamma_i$ is computed up to the search radius $R$.],
      placement: auto,
      label: <fig:svf>,
    )
  ]
)

#figure(
  image("./figs/svf_cones.pdf", width: 100%),
  placement: auto,
  caption: [The horizon cone for $gamma$ = #qty("15", "deg"), #qty("30", "deg"), and #qty("60", "deg"): the grey band of the hemisphere, below the cone, is the hidden sky. Above each: the hidden share of the hemisphere ($sin gamma$) and of the diffuse radiation on a horizontal surface ($sin^2 gamma$, see @fig:svf_sin_sin2).],
) <fig:svf_cones>

Let us first consider the case where the horizon has the same elevation angle $gamma$ in every direction.
The visible sky is then the part of the hemisphere above a cone with apex $v$ (see @fig:svf_cones), and its solid angle is $2 pi (1 - sin gamma)$ (the solid angle of the complete hemisphere is $2 pi$).
#note[solid angle]
// TODO: solid angle in Appendix add info about solid angle
//  https://www.mathwords.com/s/solid_angle.htm
The visible portion of the sky is thus $(1 - sin gamma)$, and with $n$ directions the sky-view factor is obtained by averaging this quantity:

$ "SVF" = 1 - frac(1, n) sum_(i=1)^n sin gamma_i $

The values range from 1 (the entire hemisphere is visible; this is the case on exposed locations such as peaks) to 0 (the sky is completely obstructed; this happens in deep sinks and at the bottom of deep valleys).
In practice, the two parameters to set are the number of directions $n$ (8 or 16 is common) and the search radius $R$, which should be chosen according to the scale of the features of interest.
Observe that both parameters influence the result: with too few directions, narrow obstacles lying between 2 rays are missed, and with a search radius that is too small, the distant terrain is ignored; in both cases the terrain looks less obstructed than it is, and the computed SVF is thus an overestimation of the true value.

Observe also that this definition is purely geometric: it measures which portion of the hemisphere is visible, and every part of the sky counts equally.
However, the SVF is often used as a proxy for the diffuse radiation received by a horizontal surface (eg in urban climatology), and for this purpose the parts of the sky do not count equally.
Light coming from close to the horizon reaches a horizontal surface at a grazing angle and is spread over a large area (like the beam of a torch held at a low angle), while light from the zenith reaches it head-on.
If each part of the sky is weighted accordingly (by the cosine of the angle between the incoming light and the vertical), the visible portion of the sky in a direction with horizon angle $gamma$ becomes $(1 - sin^2 gamma)$, and:

$ "SVF"_"rad" = 1 - frac(1, n) sum_(i=1)^n sin^2 gamma_i $

For instance, a horizon at #qty("30", "deg") hides 50% of the hemisphere, but only 25% of the diffuse radiation reaching a horizontal surface (see @fig:svf_cones and @fig:svf_sin_sin2): the bands of sky close to the horizon form a large part of the hemisphere, but they bring little radiation to a horizontal surface.
It is therefore important to verify which definition a given software implements.

#figure(
  image("./figs/svf_sin_sin2.pdf", width: 100%),
  caption: [The sky hemisphere divided into bands of #qty("10", "deg") of elevation. *(a)* The share of the hemisphere of each band, used for the (geometric) SVF; *(b)* the share of the diffuse radiation received by a horizontal surface from each band, used for $"SVF"_"rad"$. The hatched bands are hidden by a horizon at #qty("30", "deg").],
  placement: auto,
) <fig:svf_sin_sin2>

#box-practice("Sky-view factor computation in practice")[
  The QGIS plugin UMEP (Urban Multi-scale Environmental Predictor: #link("https://umep-docs.readthedocs.io")) provides tools for calculating the sky-view factor from gridded DSMs.

  The tool allows for separate analysis of building and tree contributions, assuming a transmissivity of light through the vegetation based on tree species.
]

// TODO: stuff about UMEP
// UMEP does it for buildings and separately for trees also (assuming a transmissivity of light through the vegetation, usually based on the tree species).
// https://umep-docs.readthedocs.io/en/latest/pre-processor/Urban%20Geometry%20Sky%20View%20Factor%20Calculator.html
// 
// add that the discretisation of the horizon angles leads to a loss of detail in complex environments, and that it's an upper bound on the SVF (an overestimation) since we can miss obstacles (which would lower the SVF value)

=== Using point clouds

Computing the SVF from a point cloud requires considering the full 3D geometry of the surroundings, including buildings, trees, and terrain.
This is needed because with real 3D objects 1 horizon angle per direction no longer suffices: gaps in the canopy, and overhangs (eg balconies or bridges), mean that the sky visible in one direction cannot be summarised by a single angle.
As for the fisheye method, the sky hemisphere is divided into cells, each weighted by its solid angle, and many rays are cast from the viewpoint to determine whether they intersect any of the points in the cloud.
While this method can capture complex occlusion patterns more accurately than gridded approaches, it is computationally intensive, and the result depends on the density of the point cloud and on how the points are classified (vegetation points, for instance, are often given a transmissivity).
In practice, a gridded DSM derived from the same point cloud is often used instead, as a compromise between accuracy and computation time.


== Notes and comments

The 'tangent algorithm' to compute viewsheds was first described by #citet(<Blelloch90>).

The description here is inspired by that of #citet(<DeFloriani99-1>).

#citet(<Newell72>) first proposed the depth-sorting algorithm and the decomposition necessary when polygons in the scene cannot be sorted from furthest to closest.

#citet(<Edelsbrunner90>) proved that Delaunay triangulations, in any dimensions, are acyclic.

A good explanation of the fisheye projection (from hemisphere to a plane) can be found at #link("https://paulbourke.net/dome/fisheye/").

The QGIS plugin UMEP is based on the paper #citet(<Lindberg18>). 

== Exercises

+ Explain why the spacing in @fig:los\c along the profile has points that are not equally spaced.
+ The sky-view factor of a location is computed with $n = 8$ equally spaced directions. What is the SVF if the horizon elevation angle is #qty("30", "degree") in all directions? And if it is #qty("0", "degree") in 4 directions and #qty("60", "degree") in the 4 others?
+ In a fisheye image, do the pixels close to the centre or those close to the border of the image represent a larger part of the sky? What would happen to the SVF if one simply counted the sky pixels without weighting them?
+ You are given a 2.75D terrain of an area, it is composed of triangles, and your aim is to perform line-of-sight queries between some locations. Describe the algorithm that you will implement to perform the queries.
