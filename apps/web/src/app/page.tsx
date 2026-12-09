import { redirect } from 'next/navigation';

/** The front door leads to the requests, the screen a manager opens the day with. */
export default function Home() {
  redirect('/requests');
}
