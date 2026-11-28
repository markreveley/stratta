// -*- mode: Bluespec; -*-
//
// How a thread labels and settles its permission requests, as sets and maps, so that
// its rules can be proved for any number of requests and not only checked on a few.
// A trial beside timeline.qnt, which models the whole thread as a list of items.
module requests {
  // The requests an agent may raise.
  const REQS: Set[str]

  var raised: Set[str]      // the requests raised so far
  var label: str -> int     // each raised request's label, as a number (a = 0)
  var status: str -> str    // none, pending, approved, denied or expired
  var nextLabel: int             // the next label to give

  action init = all {
    raised' = Set(),
    label' = REQS.mapBy(r => -1),
    status' = REQS.mapBy(r => "none"),
    nextLabel' = 0,
  }

  // The agent raises a request. It gets the thread's next label and waits.
  action raise(r) = all {
    not(raised.contains(r)),
    raised' = raised.union(Set(r)),
    label' = label.set(r, nextLabel),
    status' = status.set(r, "pending"),
    nextLabel' = nextLabel + 1,
  }

  // The operator answers a request that waits.
  action answer(r, decision) = all {
    raised.contains(r),
    status.get(r) == "pending",
    status' = status.set(r, decision),
    raised' = raised,
    label' = label,
    nextLabel' = nextLabel,
  }

  // The turn ends: every request that still waits expires.
  action turnEnd = all {
    status' = REQS.mapBy(r => if (status.get(r) == "pending") "expired" else status.get(r)),
    raised' = raised,
    label' = label,
    nextLabel' = nextLabel,
  }

  action step = {
    nondet r = REQS.oneOf()
    nondet d = Set("approved", "denied").oneOf()
    any { raise(r), answer(r, d), turnEnd }
  }

  // A label is never reused: two different requests never carry the same label.
  val labelsNeverReused = raised.forall(a => raised.forall(b => label.get(a) == label.get(b) implies a == b))

  // What makes that provable step by step: every label given so far is below the next one.
  val labelsBelowNext = raised.forall(a => label.get(a) < nextLabel)

  // Bookkeeping the proof needs said out loud: both maps have an entry for every request.
  val labelKeys = label.keys() == REQS
  val statusKeys = status.keys() == REQS
}

module requests3 {
  import requests(REQS = Set("r1", "r2", "r3")).*
}
