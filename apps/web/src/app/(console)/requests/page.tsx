'use client';

import Link from 'next/link';
import { Suspense } from 'react';
import { RequestConsole } from '@/components/requests/request-console';
import { useMe } from '@/lib/me';

export default function RequestsPage() {
  const me = useMe();

  if (me.isPending) return <p className="text-muted-foreground">Loading…</p>;

  // The console is the manager's. Residents and technicians file and work
  // requests in the app; their own list here would be a second, worse app.
  if (me.data?.role !== 'manager') {
    return (
      <div className="flex flex-col gap-2">
        <h1 className="text-2xl font-semibold">Requests</h1>
        <p className="text-muted-foreground">
          The requests console is for managers. Residents and technicians work with requests in the
          Porter app. <Link href="/properties" className="underline underline-offset-4">See buildings</Link>
        </p>
      </div>
    );
  }

  // `useSearchParams` reads the URL only in the browser; Next asks for a
  // boundary around it so the rest of the page can still be prerendered.
  return (
    <Suspense fallback={<p className="text-muted-foreground">Loading requests…</p>}>
      <RequestConsole />
    </Suspense>
  );
}
