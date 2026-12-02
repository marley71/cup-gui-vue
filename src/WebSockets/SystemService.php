<?php namespace Marley71\CupGuiVue\WebSockets;

use Illuminate\Support\Arr;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Process;
use Ratchet\ConnectionInterface;

class SystemService extends ServiceInterface
{
    protected $mobile = false;

    public function __construct($mobile=false)
    {
        parent::__construct($mobile);
        $this->mobile = $mobile;
        $this->envVars = [];
        $this->prefix = 'system';
        $this->commands = [
            [
                'command' => 'publish',
                'description' => 'Pubblica l\'interfaccia nel modulo web da importare',
                'params' => [],
            ],
            [
                'command' => 'translate',
                'description' => 'Aggiorna le traduzioni',
                'params' => [],
            ],
//            [
//                'command' => 'templates',
//                'description' => 'Compilazione sass template e layout',
//                'params' => [],
//            ],
            [
                'command' => 'save-config',
                'description' => 'Salvataggio impostazioni template',
                'params' => [
                    'config' => 'json',
                ],
            ],
        ];
        if ($this->mobile) {
            $this->commands[] = [
                'command' => 'create-android-app',
                'description' => 'Crea la cartella android per la compilazione dell\'app Android',
                'params' => [],
            ];
            $this->commands[] = [
                'command' => 'create-ios-app',
                'description' => 'Crea la cartella ios per la compilazione dell\'app iOS',
                'params' => [],
            ];
        }
    }

    /**
     * Implementazione del metodo astratto do.
     *
     * @param string $action
     * @return void
     */
    public function doAction(string $action,array $data)
    {
        switch ($action) {
            case 'publish':
            case 'translate':
            case 'create-android-app':
            case 'create-ios-app':
            //case 'templates':
                $shell_command = dirname(__FILE__) . '/shell_commands/deploy.sh';
                $shell_param = $action;
                //echo "command " . $shell_command .  " shell param " . $shell_param;
                $result = Process::forever()->env($this->mobile?self::getEnvVarsMobile():self::getEnvVars())
                    ->run('bash ' . "$shell_command $shell_param", function (string $type, string $output) use ($action) {
                        //echo $output;
                        $response = [
                            'msg' => $output,
                            'error' => $type == 'out'?0:1,
                            'type' => $type,
                            'command' => $action,
                        ];
                        $this->send($response);
                    });
                $response = [
                    'msg' => "command $action exit code " . $result->exitCode(),
                    'type' => 'end',
                    'command' => $action,
                    'error' => 0,
                ];
                $this->send($response);
                break;
            case 'save-config':
                $config = Arr::get(Arr::get($data,'params',[]),'config',[]);
                Log::info('config ');
                Log::info(print_r($config,true));
                $guiFolder = $this->mobile?config('cup-gui-vue.application_path_mobile'):config('cup-gui-vue.application_path');
                file_put_contents($guiFolder.'/src/application/config/templateConfig.json',json_encode($config,JSON_PRETTY_PRINT));
                $response = [
                    'msg' => "configurazione salvata in " . $guiFolder.'/src/application/config/templateConfig.json',
                    'type' => 'end',
                    'command' => $action,
                    'error' => 0,
                ];
                $this->send($response);
                break;
            default:
                throw new \Exception( 'system service action non gestita ' . Arr::get($data,'action'));
        }
    }

    public static function getEnvVars() {
        return array_merge(parent::getEnvVars(),[
            'APPLICATION_PATH' => config('cup-gui-vue.application_path')
        ]);
    }

    public static function getEnvVarsMobile() {
        return array_merge(parent::getEnvVarsMobile(),[
            'APPLICATION_PATH' => config('cup-gui-vue.application_path_mobile')
        ]);
    }
}
