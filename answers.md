### Checkpoint 1: Hot-Reload Behavior
When hot-reloading the app, the `build()` function prints again, while `initState()` does not. This happens because `initState()` is only called once when the state object is first inserted into the widget tree, whereas hot-reload forces the widget tree to rebuild to reflect code changes instantly.

### Section 4: The Necessity of setState()
The screen stopped updating because modifying a variable outside of `setState()` updates the data in memory but fails to notify Flutter that it needs to redraw the UI; calling an empty `setState(() {})` works because it explicitly triggers the framework's `build()` method to run and refresh the screen with the current data.