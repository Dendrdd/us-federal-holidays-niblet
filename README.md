# U.S. Federal Holidays — Niblet

A compact 64×32 display that automatically shows the next U.S. federal holiday, its observed date, weekday, and days remaining. It includes all 11 federal holidays and an optional text color and timezone setting.

The holiday name, blue date line, and day count are spaced across the display to keep the top lines clear.

## Federal holiday rules

Fixed-date holidays are observed Friday when the statutory date falls on Saturday and Monday when it falls on Sunday. The app uses observed dates to decide what is next, including New Year's Day observed on December 31 of the preceding year. It calculates the third Monday in January and February, last Monday in May, first Monday in September, second Monday in October, and fourth Thursday in November.

## Validate and preview in Ubuntu/WSL

Install the official Niblet CLI, then run:

```sh
niblet apps validate .
niblet serve .
```

Open `http://localhost:8080` to inspect the live preview. To save a preview image:

```sh
niblet apps preview . -o preview.webp
```

Check the result at its native 64×32 size. Then authenticate and submit when ready:

```sh
niblet auth login
niblet apps push .
niblet apps submit . --public
niblet apps status .
```

Catalog publication requires Niblet's review. A public GitHub repository by itself does not publish the app.

