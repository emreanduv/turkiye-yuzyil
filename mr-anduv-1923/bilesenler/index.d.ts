import type * as React from 'react';
/** Buton: birincil (al) ekranda en fazla bir kez. */
export interface ButonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> { tur?: 'birincil' | 'sessiz' | 'tehlike' }
export declare function Buton(props: ButonProps): React.ReactElement;
/** FM2010 tarzı başlık bantlı panel. */
export interface PanelProps { baslik?: string; sag?: React.ReactNode; bant?: 'lacivert' | 'bordo'; className?: string; children?: React.ReactNode }
export declare function Panel(props: PanelProps): React.ReactElement;
export interface RozetProps { ton?: 'notr' | 'al' | 'altin' | 'gok' | 'yesil'; children?: React.ReactNode }
export declare function Rozet(props: RozetProps): React.ReactElement;
export interface SkorKartiProps { ev: string; dep: string; evGol: number; depGol: number; dakika?: number; canli?: boolean }
export declare function SkorKarti(props: SkorKartiProps): React.ReactElement;
/** Kaydırma konumunu `anahtar` ile saklar: sekmeye basınca menü başa dönmez. */
export interface SekmeCubuguProps { sekmeler: string[]; secili?: number; onSec?: (i: number) => void; anahtar?: string }
export declare function SekmeCubugu(props: SekmeCubuguProps): React.ReactElement;
/** Açılışın ilk ekranı; hiçbir zaman atlanmaz. */
export interface DilSecimiProps { diller?: [string, string][]; secili?: string; onSec?: (kod: string) => void }
export declare function DilSecimi(props: DilSecimiProps): React.ReactElement;
/** Ana ekranda zorunlu imza satırı. */
export interface ImzaProps { className?: string }
export declare function Imza(props: ImzaProps): React.ReactElement;
declare global { interface Window { Anduv: { Buton: typeof Buton; Panel: typeof Panel; Rozet: typeof Rozet; SkorKarti: typeof SkorKarti; SekmeCubugu: typeof SekmeCubugu; DilSecimi: typeof DilSecimi; Imza: typeof Imza } } }
