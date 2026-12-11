const iso = (d) => new Date(d.getTime() - d.getTimezoneOffset() * 60000).toISOString();

export const hoje = () => iso(new Date()).slice(0, 10);
export const agora = () => iso(new Date()).slice(0, 16);
export const emDias = (n) => iso(new Date(Date.now() + n * 86400000)).slice(0, 10);
export const dia = (d) => (d ? d.slice(0, 10) : d);
export const diasEntre = (a, b) => Math.round((new Date(dia(a)) - new Date(dia(b))) / 86400000);
