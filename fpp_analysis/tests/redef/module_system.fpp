# A module definition resides in every name group but the system name group
# (NameGroup.groups of the reference), so a module may have the name of a
# system at the same level

deployment topology T {}

system M: T

module M { }
