module M {

  @ A state machine whose signals, actions and guards carry
  @ every kind of type
  state machine Types {

    @ An action with an alias of a primitive type
    action aliasAction: Index
    action primitiveAction: F64
    action boolAction: bool
    action stringAction: string
    action aliasStringAction: Name
    action abstractAction: Abstract
    action arrayAction: A
    action structAction: S
    action enumAction: E
    action noAction

    guard aliasGuard: Index
    guard structGuard: S
    guard noGuard

    signal aliasSignal: Index
    signal primitiveSignal: F64
    signal boolSignal: bool
    signal stringSignal: string
    signal aliasStringSignal: Name
    signal abstractSignal: Abstract
    signal arraySignal: A
    @ A signal with a struct
    signal structSignal: S
    signal enumSignal: E
    signal noSignal

    initial do { noAction } enter Outer

    @ An outer state
    state Outer {

      initial enter Inner

      on noSignal if noGuard do { noAction } enter Done

      @ An inner state
      state Inner {
        entry do { noAction, noAction }
        exit do { noAction }
        on aliasSignal if aliasGuard do { aliasAction, noAction } enter Other
        on primitiveSignal do { primitiveAction }
        on boolSignal do { boolAction } enter Inner
        on stringSignal do { stringAction }
        on aliasStringSignal do { aliasStringAction }
        on abstractSignal do { abstractAction }
        on arraySignal do { arrayAction }
        on structSignal enter Choice
        on enumSignal do { enumAction } enter Outer
      }

      state Other {
        on structSignal if structGuard do { structAction } enter Choice
      }

      @ A choice with a typed guard
      choice Choice {
        if structGuard do { structAction, noAction } enter Inner \
        else do { noAction } enter Done
      }

    }

    state Done

  }

}
