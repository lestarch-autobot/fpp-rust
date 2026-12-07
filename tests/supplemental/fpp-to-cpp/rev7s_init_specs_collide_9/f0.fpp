# init specifiers of every phase on every instance, in reverse order
passive component C {
  sync input port i: P
}
constant phxAaAaAaAa = 0
constant phxAaAaAaBB = 1
constant phxAaAaBBAa = 2
constant phxAaAaBBBB = 3
constant phxAaBBAaAa = 4
constant phxAaBBAaBB = 5
constant phxAaBBBBAa = 6
constant phxAaBBBBBB = 7
constant phxBBAaAaAa = 8
instance xAaAaAaAa: C base id 256 {
  phase phxAaBBAaBB """
  code xAaAaAaAa xAaBBAaBB
  """
  phase phxAaBBAaAa """
  code xAaAaAaAa xAaBBAaAa
  """
  phase phxAaAaBBBB """
  code xAaAaAaAa xAaAaBBBB
  """
  phase phxAaAaBBAa """
  code xAaAaAaAa xAaAaBBAa
  """
  phase phxAaAaAaBB """
  code xAaAaAaAa xAaAaAaBB
  """
  phase phxAaAaAaAa """
  code xAaAaAaAa xAaAaAaAa
  """
}
instance xAaAaAaBB: C base id 512 {
  phase phxAaBBAaBB """
  code xAaAaAaBB xAaBBAaBB
  """
  phase phxAaBBAaAa """
  code xAaAaAaBB xAaBBAaAa
  """
  phase phxAaAaBBBB """
  code xAaAaAaBB xAaAaBBBB
  """
  phase phxAaAaBBAa """
  code xAaAaAaBB xAaAaBBAa
  """
  phase phxAaAaAaBB """
  code xAaAaAaBB xAaAaAaBB
  """
  phase phxAaAaAaAa """
  code xAaAaAaBB xAaAaAaAa
  """
}
instance xAaAaBBAa: C base id 768 {
  phase phxAaBBAaBB """
  code xAaAaBBAa xAaBBAaBB
  """
  phase phxAaBBAaAa """
  code xAaAaBBAa xAaBBAaAa
  """
  phase phxAaAaBBBB """
  code xAaAaBBAa xAaAaBBBB
  """
  phase phxAaAaBBAa """
  code xAaAaBBAa xAaAaBBAa
  """
  phase phxAaAaAaBB """
  code xAaAaBBAa xAaAaAaBB
  """
  phase phxAaAaAaAa """
  code xAaAaBBAa xAaAaAaAa
  """
}
instance xAaAaBBBB: C base id 1024 {
  phase phxAaBBAaBB """
  code xAaAaBBBB xAaBBAaBB
  """
  phase phxAaBBAaAa """
  code xAaAaBBBB xAaBBAaAa
  """
  phase phxAaAaBBBB """
  code xAaAaBBBB xAaAaBBBB
  """
  phase phxAaAaBBAa """
  code xAaAaBBBB xAaAaBBAa
  """
  phase phxAaAaAaBB """
  code xAaAaBBBB xAaAaAaBB
  """
  phase phxAaAaAaAa """
  code xAaAaBBBB xAaAaAaAa
  """
}
instance xAaBBAaAa: C base id 1280 {
  phase phxAaBBAaBB """
  code xAaBBAaAa xAaBBAaBB
  """
  phase phxAaBBAaAa """
  code xAaBBAaAa xAaBBAaAa
  """
  phase phxAaAaBBBB """
  code xAaBBAaAa xAaAaBBBB
  """
  phase phxAaAaBBAa """
  code xAaBBAaAa xAaAaBBAa
  """
  phase phxAaAaAaBB """
  code xAaBBAaAa xAaAaAaBB
  """
  phase phxAaAaAaAa """
  code xAaBBAaAa xAaAaAaAa
  """
}
instance xAaBBAaBB: C base id 1536 {
  phase phxAaBBAaBB """
  code xAaBBAaBB xAaBBAaBB
  """
  phase phxAaBBAaAa """
  code xAaBBAaBB xAaBBAaAa
  """
  phase phxAaAaBBBB """
  code xAaBBAaBB xAaAaBBBB
  """
  phase phxAaAaBBAa """
  code xAaBBAaBB xAaAaBBAa
  """
  phase phxAaAaAaBB """
  code xAaBBAaBB xAaAaAaBB
  """
  phase phxAaAaAaAa """
  code xAaBBAaBB xAaAaAaAa
  """
}
instance xAaBBBBAa: C base id 1792 {
  phase phxAaBBAaBB """
  code xAaBBBBAa xAaBBAaBB
  """
  phase phxAaBBAaAa """
  code xAaBBBBAa xAaBBAaAa
  """
  phase phxAaAaBBBB """
  code xAaBBBBAa xAaAaBBBB
  """
  phase phxAaAaBBAa """
  code xAaBBBBAa xAaAaBBAa
  """
  phase phxAaAaAaBB """
  code xAaBBBBAa xAaAaAaBB
  """
  phase phxAaAaAaAa """
  code xAaBBBBAa xAaAaAaAa
  """
}
instance xAaBBBBBB: C base id 2048 {
  phase phxAaBBAaBB """
  code xAaBBBBBB xAaBBAaBB
  """
  phase phxAaBBAaAa """
  code xAaBBBBBB xAaBBAaAa
  """
  phase phxAaAaBBBB """
  code xAaBBBBBB xAaAaBBBB
  """
  phase phxAaAaBBAa """
  code xAaBBBBBB xAaAaBBAa
  """
  phase phxAaAaAaBB """
  code xAaBBBBBB xAaAaAaBB
  """
  phase phxAaAaAaAa """
  code xAaBBBBBB xAaAaAaAa
  """
}
instance xBBAaAaAa: C base id 2304 {
  phase phxAaBBAaBB """
  code xBBAaAaAa xAaBBAaBB
  """
  phase phxAaBBAaAa """
  code xBBAaAaAa xAaBBAaAa
  """
  phase phxAaAaBBBB """
  code xBBAaAaAa xAaAaBBBB
  """
  phase phxAaAaBBAa """
  code xBBAaAaAa xAaAaBBAa
  """
  phase phxAaAaAaBB """
  code xBBAaAaAa xAaAaAaBB
  """
  phase phxAaAaAaAa """
  code xBBAaAaAa xAaAaAaAa
  """
}
topology T {
  instance xBBAaAaAa
  instance xAaBBBBBB
  instance xAaBBBBAa
  instance xAaBBAaBB
  instance xAaBBAaAa
  instance xAaAaBBBB
  instance xAaAaBBAa
  instance xAaAaAaBB
  instance xAaAaAaAa
}
