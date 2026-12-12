//2-to-1 mux from gates: y = s ? d1 : d0
module mux2(
    input d0,
    input d1,
    input s,
    output y
);
    wire ns, a0, a1;
    not (ns, s);
    and (a0, d0, ns);
    and (a1, d1, s);
    or  (y, a0, a1);
endmodule