
[![CC4](https://mirrors.creativecommons.org/presskit/buttons/80x15/svg/by.svg)](http://creativecommons.org/licenses/by/4.0/) [![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.3992107.svg)](https://doi.org/10.5281/zenodo.3992107) [![extras](https://img.shields.io/badge/videos-tudelft3d.github.io/terrainbook%2F-fea93b)](https://tudelft3d.github.io/terrainbook/)

# Computational modelling of terrains

<img src="docs/assets/img/cover.png" alt="Book cover" width="250">

The book *Computational modelling of terrains* presents an overview of algorithms and methodologies to reconstruct terrains, to manipulate them, and to extract information from them.
It covers different representations of terrains (eg TINs, rasters, point clouds, contour lines), discusses different applications (visibility analysis, runoff modelling, etc.), presents techniques to handle large datasets, and discusses related topics such as global elevation models and bathymetric datasets.

The book is currently used for the course [Digital terrain modelling (GEO1015)](https://3d.bk.tudelft.nl/courses/geo1015/) in the [MSc Geomatics for the Built Environment at the Delft University of Technology](http://geomatics.tudelft.nl) in the Netherlands.
The course is tailored for MSc students who have already followed an introductory course in GIS and in programming.

Each chapter is a lesson in the course, and each lesson is accompanied by a video introducing the key ideas and/or explaining some parts of the lessons.

## Authors

* [@hugoledoux](https://github.com/hugoledoux/)
* [@kenohori](https://github.com/kenohori/)
* [@ylannl](https://github.com/ylannl/)
* [@evetion](https://github.com/evetion/) 


## PDF version

[The latest version of the book in PDF can be downloaded here](https://github.com/tudelft3d/terrainbook/releases)


## Compilation of the book

Until v2025 the book was written in LaTeX, and we converted it to [Typst](https://typst.app) for the v2026 version.
The LaTeX original files are still present for a while if errors are identified we can check the original source.

The book uses the [IBM Plex](https://github.com/IBM/plex) superfamily, bundled here (in folder `./fonts/`) so that the PDF renders identically on every machine (macOS, Linux, CI).

If you don't have the fonts installed on your machine, you can specify the fonts folder:

```
typst compile --font-path fonts main.typ
```


### HTML version

The website has an HTML version of the book (one page per chapter, in `docs/book/`), built with Typst's experimental HTML and bundle export (Typst >= 0.15):

```
./build-html.sh
```

`docs/book/` is not in git: the GitHub Actions workflow `.github/workflows/pages.yml` builds it, together with the Jekyll website in `docs/`, and deploys both to GitHub Pages on every push to `main`.


## Errors? Feedback?

Please report errors, typos, and suggestions for improvements [as issues](https://github.com/tudelft3d/terrainbook/issues).


## Videos and extra material

Most chapters have a short YouTube video explaining the key concepts, and some chapters have extra material. Available at [https://tudelft3d.github.io/terrainbook/](https://tudelft3d.github.io/terrainbook/)


## Open material

This work is licensed under a <a rel="license" href="http://creativecommons.org/licenses/by/4.0/">Creative Commons Attribution 4.0 International License</a>.
