struct nelua_optional_cstring_ {
  char* v;
};
nelua_optional_cstring_ nelua_optional_cstring____convert_1(char* value) {
  nelua_optional_cstring_ self = (nelua_optional_cstring_){0};
  self.v = value;
  return self;
}
bool nelua_optional_cstring__has(nelua_optional_cstring__ptr self) {
  return (self->v != (char*)NULL);
}
nelua_optional_cstring_ nullable_c_find_separator(char* s) {
  return nelua_optional_cstring____convert_1(strchr(s, 58));
}
bool has_separator(char* s) {
  {
    nelua_optional_cstring_ __iflocal_1 = nullable_c_find_separator(s);
    if(nelua_optional_cstring__has((&__iflocal_1))) {
      char* sep = __iflocal_1.v;
      return ((*(char*)nelua_assert_deref(sep)) == 58);
    }
  }
  return false;
}
