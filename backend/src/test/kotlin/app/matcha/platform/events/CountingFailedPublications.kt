package app.matcha.platform.events

import org.springframework.modulith.events.AbandonPolicy
import org.springframework.modulith.events.FailedEventPublications
import org.springframework.modulith.events.ResubmissionOptions

/** Counts resubmissions instead of sending anything, to see how often the outbox retries. */
class CountingFailedPublications : FailedEventPublications {
    var resubmissions = 0
        private set

    override fun resubmit(options: ResubmissionOptions) {
        resubmissions++
    }

    override fun applyAbandonPolicy() = Unit

    override fun applyAbandonPolicy(policy: AbandonPolicy) = Unit
}
