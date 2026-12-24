"
I say that something looks wrong while a program is computed, and the computation goes on. Nobody hears me, unless they ask:

	[ program compute ] on: DLWarning do: [ :warning |
		warning messageText traceCr.
		warning resume ]
"
Class {
	#name : 'DLWarning',
	#superclass : 'Notification',
	#category : 'Datalog-Core-Errors',
	#package : 'Datalog-Core',
	#tag : 'Errors'
}
