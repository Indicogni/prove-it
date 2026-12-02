<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Half of soundness: "if the table has an entry for the route, the answer is the backend of such an entry". It never says that a route with no entry gets `none`, so a lookup that sends unknown routes to a default backend survives.
