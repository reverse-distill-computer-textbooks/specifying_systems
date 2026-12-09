# Specifying Systems

Original notes for Leslie Lamport’s 2002 book *Specifying Systems*. All 18 chapters follow the [author’s numbered contents](https://lamport.azurewebsites.net/tla/book-02-02-28.pdf#page=7). The [book page](https://lamport.azurewebsites.net/tla/book.html) links to the corrections and original supporting files.

## Read locally

From the repository root, serve the notes so the browser can load the index and Markdown:

~~~sh
python3 -m http.server 8000 --bind 127.0.0.1
~~~

Open http://127.0.0.1:8000. The reader uses pinned CDN libraries for Markdown and highlighting. It offers search, section links and source previews. Or [start directly in Markdown](chapters/00.md).

## Run the depot lab

No dependencies for the Python and Rust state explorers beyond Python 3 and a Rust compiler supporting the 2021 edition:

~~~sh
python3 examples/depot.py
rustc --edition=2021 examples/depot.rs -o /tmp/depot-study
/tmp/depot-study
~~~

For temporal checks, get the tla2tools.jar asset from the [TLA+ 1.7.4 release](https://github.com/tlaplus/tlaplus/releases/tag/v1.7.4) (TLC 2.19). Set TLC_JAR to its absolute path, then run:

~~~sh
sh models/check.sh "$TLC_JAR"
~~~

The script expects one passing model and two failures: eventual delivery without fairness, and capacity with an intentionally wrong guard. These results apply to a finite model, not an unbounded implementation. The MIT license applies to the original material here, not the author’s linked book and resources.
