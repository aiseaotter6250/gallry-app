export const onRequestGet: PagesFunction<Env> = async (context) => {
  const { env } = context;

  try {
    const { results } = await env.gallery_db
      .prepare("SELECT * FROM works")
      .all();
    return Response.json(results);
  } catch (err: any) {
    return new Response(err.message, { status: 500 });
  }
};
